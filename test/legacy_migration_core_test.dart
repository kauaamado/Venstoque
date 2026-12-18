import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/legacy_migration_core.dart';
import 'support/legacy_fixture.dart';

void main() {
  const empresaId = '00000000-0000-4000-8000-000000000001';

  test('converte valores por centavos e gera data explícita de Brasília', () {
    expect(moneyToCents(0.1 + 0.2), 30);
    expect(centsToDouble(3155040), 31550.4);
    expect(
      brasiliaIsoFromEpochMillis(
          DateTime.utc(2026, 8, 1, 2).millisecondsSinceEpoch),
      '2026-07-31T23:00:00.000-03:00',
    );
    expect(
      brasiliaIsoFromEpochMillis(
        DateTime.utc(2026, 8, 1, 2).millisecondsSinceEpoch,
        addDays: 30,
      ),
      '2026-08-30T23:00:00.000-03:00',
    );
  });

  group('comparação de datas civis', () {
    const expected = '2026-08-31T23:00:00.000-03:00';

    test('aceita o mesmo dia preservando o deslocamento UTC-3', () {
      expect(sameCalendarDate('2026-08-31', expected), isTrue);
    });

    test('rejeita uma data adjacente', () {
      expect(sameCalendarDate('2026-09-01', expected), isFalse);
    });

    test('rejeita valor remoto inválido ou ausente', () {
      expect(sameCalendarDate('31/08/2026', expected), isFalse);
      expect(sameCalendarDate('2026-02-30', expected), isFalse);
      expect(sameCalendarDate(null, expected), isFalse);
    });
  });

  test('comparação de data_venda continua sendo por instante', () {
    expect(
      sameInstant(
        '2026-09-01T02:00:00.000Z',
        '2026-08-31T23:00:00.000-03:00',
      ),
      isTrue,
    );
    expect(
      sameInstant(
        '2026-08-31T23:00:00.000Z',
        '2026-08-31T23:00:00.000-03:00',
      ),
      isFalse,
    );
  });

  test('preserva vendas sem identidade em um único Consumidor Final', () {
    final plan = buildLegacyMigrationPlan(legacySourceFixture());

    final consumer = plan.clientes.singleWhere(
      (cliente) => cliente.nome == legacyMigrationConsumerName,
    );
    expect(consumer.legacyId, 0);
    expect(plan.clientes, hasLength(3));

    final consumerSales = plan.vendas
        .where((venda) => venda.clienteLegacyId == consumer.legacyId)
        .map((venda) => venda.legacyId)
        .toSet();
    expect(consumerSales, {180, 464});
    expect(plan.parcelas, hasLength(3));
    expect(
      plan.parcelas
          .singleWhere((parcela) => parcela.vendaLegacyId == 464)
          .valorCentavos,
      500,
    );
  });

  test('vincula venda órfã 2017 sem identidade ao Consumidor Final', () {
    final source = legacySourceFixture();
    (source['sales'] as List<dynamic>).add({
      'q': 2017,
      'u': 2026,
      'v': 1766000000000,
      'w': 100.0,
      'x': 100.0,
      'y': 'Item teste 2017',
      'z': 1766000000000,
      'A': 0,
      'B': '',
      'C': '',
      'D': 0.0,
      'E': '',
    });

    final plan = buildLegacyMigrationPlan(source);
    final sale2017 = plan.vendas.singleWhere((v) => v.legacyId == 2017);
    expect(sale2017.clienteLegacyId, 0);
  });

  test('rejeita venda órfã sem identidade fora da lista permitida', () {
    final source = legacySourceFixture();
    (source['sales'] as List<dynamic>).add({
      'q': 99999,
      'u': 2026,
      'v': 1766000000000,
      'w': 50.0,
      'x': 50.0,
      'y': 'Item órfão desconhecido',
      'z': 1766000000000,
      'A': 0,
      'B': '',
      'C': '',
      'D': 0.0,
      'E': '',
    });

    expect(
      () => buildLegacyMigrationPlan(source),
      throwsA(isA<LegacyMigrationException>()),
    );
  });

  test('dry-run não grava registros', () async {
    final gateway = _FakeGateway();
    final report = await LegacyMigrationRunner(gateway).run(
      plan: buildLegacyMigrationPlan(legacySourceFixture()),
      empresaId: empresaId,
      apply: false,
    );

    expect(report.dryRun, isTrue);
    expect(report.expected['vendas'], 4);
    expect(gateway.totalInsertCalls, 0);
  });

  test('relatório de falha mantém hash e projeto', () async {
    final gateway = _FakeGateway()..failOnProducts = true;
    final sha = 'a' * 64;
    await expectLater(
      LegacyMigrationRunner(gateway).run(
        plan: buildLegacyMigrationPlan(legacySourceFixture()),
        empresaId: empresaId,
        apply: true,
        sourceSha256: sha,
        projectRef: 'local',
      ),
      throwsA(
        isA<LegacyMigrationExecutionException>()
            .having((e) => e.report.toJson()['source_sha256'], 'sha', sha)
            .having((e) => e.report.toJson()['project_ref'], 'ref', 'local'),
      ),
    );
  });

  test('requireEmpty aborta quando o tenant já tem dados', () async {
    final gateway = _FakeGateway()
      ..clientes = [
        {'id': 'c1', 'legacy_id': 1, 'nome': 'Remoto'},
      ];
    await expectLater(
      LegacyMigrationRunner(gateway).run(
        plan: buildLegacyMigrationPlan(legacySourceFixture()),
        empresaId: empresaId,
        apply: true,
        requireEmpty: true,
      ),
      throwsA(
        isA<LegacyMigrationException>()
            .having((e) => e.message, 'message', contains('não está vazio')),
      ),
    );
    expect(gateway.totalInsertCalls, 0);
  });

  test('requireEmpty permite tenant vazio', () async {
    final plan = buildLegacyMigrationPlan(legacySourceFixture());
    final report = await LegacyMigrationRunner(_FakeGateway()).run(
      plan: plan,
      empresaId: empresaId,
      apply: true,
      requireEmpty: true,
    );
    expect(report.inserted['vendas'], plan.vendas.length);
  });

  test('divide inserções em lotes de no máximo 500 registros', () async {
    final clients = List.generate(
      501,
      (index) => LegacyMigrationCliente(
        legacyId: index + 1,
        nome: 'Cliente $index',
        celular: '',
        referencia: '',
        observacoes: '',
      ),
    );
    final gateway = _FakeGateway();
    await LegacyMigrationRunner(gateway).run(
      plan: LegacyMigrationPlan(
        clientes: clients,
        produtos: const [],
        vendas: const [],
        itens: const [],
        parcelas: const [],
        warnings: const [],
      ),
      empresaId: empresaId,
      apply: true,
    );

    expect(gateway.clienteBatchSizes, [500, 1]);
  });

  test('retoma venda existente incluindo item e parcela ausentes', () async {
    final plan = buildLegacyMigrationPlan(legacySourceFixture());
    final gateway = _FakeGateway();
    final originalCustomer = plan.clientes.singleWhere(
      (cliente) => cliente.legacyId == 1,
    );
    final consumer = plan.clientes.singleWhere(
      (cliente) => cliente.legacyId == 0,
    );
    final recovered = plan.clientes.singleWhere(
      (cliente) => cliente.legacyId < 0,
    );
    gateway.clientes = [
      {'id': 'cliente-1', ...originalCustomer.toPayload(empresaId)},
      {'id': 'cliente-0', ...consumer.toPayload(empresaId)},
      {'id': 'cliente-recuperado', ...recovered.toPayload(empresaId)},
    ];
    gateway.produtos = [
      for (final produto in plan.produtos)
        {
          'id': 'produto-${produto.nome.hashCode}',
          ...produto.toPayload(empresaId)
        },
    ];
    gateway.vendas = [
      for (final venda in plan.vendas)
        {
          'id': 'venda-${venda.legacyId}',
          ...venda.toPayload(
            empresaId: empresaId,
            clienteId: venda.clienteLegacyId == 1
                ? 'cliente-1'
                : venda.clienteLegacyId == 0
                    ? 'cliente-0'
                    : 'cliente-recuperado',
          ),
        },
    ];

    final report = await LegacyMigrationRunner(gateway).run(
      plan: plan,
      empresaId: empresaId,
      apply: true,
    );

    expect(report.inserted['clientes'], 0);
    expect(report.inserted['produtos'], 0);
    expect(report.inserted['vendas'], 0);
    expect(report.inserted['itens_venda'], 4);
    expect(report.inserted['parcelas'], 3);
  });

  test('detecta conflito de filho antes de escrever novos registros', () async {
    final plan = buildLegacyMigrationPlan(legacySourceFixture());
    final gateway = _FakeGateway();
    final clientIds = <int, String>{};
    for (final cliente in plan.clientes) {
      final id = 'cliente-${cliente.legacyId}';
      clientIds[cliente.legacyId] = id;
      gateway.clientes.add({'id': id, ...cliente.toPayload(empresaId)});
    }
    final productIds = <String, String>{};
    for (final produto in plan.produtos) {
      final id = 'produto-${produto.nome.hashCode}';
      productIds[produto.identity] = id;
      gateway.produtos.add({'id': id, ...produto.toPayload(empresaId)});
    }
    for (final venda in plan.vendas) {
      gateway.vendas.add({
        'id': 'venda-${venda.legacyId}',
        ...venda.toPayload(
          empresaId: empresaId,
          clienteId: clientIds[venda.clienteLegacyId]!,
        ),
      });
    }
    final item = plan.itens.first;
    gateway.itens.add({
      'id': 'item-conflitante',
      'venda_id': 'venda-${item.vendaLegacyId}',
      'produto_id': productIds[item.produtoIdentity],
      'quantidade': 1,
      'preco_unitario': 999.99,
      'custo_unitario': 0,
    });

    await expectLater(
      LegacyMigrationRunner(gateway).run(
        plan: plan,
        empresaId: empresaId,
        apply: true,
      ),
      throwsA(isA<LegacyMigrationException>()),
    );
    expect(gateway.totalInsertCalls, 0);
  });

  test('conflito em venda existente informa tabela e legacy_id', () async {
    final plan = buildLegacyMigrationPlan(legacySourceFixture());
    final gateway = _FakeGateway();
    final clientIds = <int, String>{};
    for (final cliente in plan.clientes) {
      final id = 'cliente-${cliente.legacyId}';
      clientIds[cliente.legacyId] = id;
      gateway.clientes.add({'id': id, ...cliente.toPayload(empresaId)});
    }
    for (final produto in plan.produtos) {
      gateway.produtos.add({
        'id': 'produto-${produto.nome.hashCode}',
        ...produto.toPayload(empresaId),
      });
    }
    for (final venda in plan.vendas) {
      gateway.vendas.add({
        'id': 'venda-${venda.legacyId}',
        ...venda.toPayload(
          empresaId: empresaId,
          clienteId: clientIds[venda.clienteLegacyId]!,
        ),
      });
    }
    gateway.vendas.first['valor_total'] = 999.99;

    await expectLater(
      LegacyMigrationRunner(gateway).run(
        plan: plan,
        empresaId: empresaId,
        apply: true,
      ),
      throwsA(
        isA<LegacyMigrationConflictException>()
            .having((e) => e.tabela, 'tabela', 'vendas')
            .having(
              (e) => e.legacyId,
              'legacyId',
              plan.vendas.first.legacyId,
            ),
      ),
    );
    expect(gateway.totalInsertCalls, 0);
  });

  test('venda remota com cliente não resolvido gera erro', () async {
    final plan = buildLegacyMigrationPlan(legacySourceFixture());
    final gateway = _FakeGateway();
    final venda = plan.vendas.first;
    gateway.vendas.add({
      'id': 'venda-${venda.legacyId}',
      ...venda.toPayload(
        empresaId: empresaId,
        clienteId: 'cliente-inexistente',
      ),
    });

    await expectLater(
      LegacyMigrationRunner(gateway).run(
        plan: plan,
        empresaId: empresaId,
        apply: true,
      ),
      throwsA(
        isA<LegacyMigrationConflictException>()
            .having((e) => e.tabela, 'tabela', 'vendas'),
      ),
    );
    expect(gateway.totalInsertCalls, 0);
  });

  test('informa lotes confirmados quando uma etapa posterior falha', () async {
    final gateway = _FakeGateway()..failOnProducts = true;

    await expectLater(
      LegacyMigrationRunner(gateway).run(
        plan: buildLegacyMigrationPlan(legacySourceFixture()),
        empresaId: empresaId,
        apply: true,
      ),
      throwsA(
        isA<LegacyMigrationExecutionException>().having(
          (error) => error.report.inserted['clientes'],
          'clientes confirmados',
          3,
        ),
      ),
    );
  });

  test('valida os totais do export legado local quando ele está disponível',
      () {
    final file = File('lib/data/db.json');
    if (!file.existsSync()) return;

    final source = Map<String, dynamic>.from(
      jsonDecode(file.readAsStringSync()) as Map,
    );
    final plan = buildLegacyMigrationPlan(source);

    // Invariantes valem para qualquer export.
    expect(plan.clientes, isNotEmpty);
    expect(plan.produtos, isNotEmpty);
    expect(plan.itens.length, plan.vendas.length);
    expect(plan.parcelas.length, lessThanOrEqualTo(plan.vendas.length));

    // Totais exatos só para exports já conferidos.
    final hash = sha256.convert(file.readAsBytesSync()).toString();
    final expected = _expectedPlanByHash[hash];
    if (expected == null) return;
    expect(plan.clientes, hasLength(expected['clientes']));
    expect(plan.produtos, hasLength(expected['produtos']));
    expect(plan.vendas, hasLength(expected['vendas']));
    expect(plan.itens, hasLength(expected['itens']));
    expect(plan.parcelas, hasLength(expected['parcelas']));
  });
}

class _FakeGateway implements LegacyMigrationGateway {
  List<Map<String, dynamic>> clientes = [];
  List<Map<String, dynamic>> produtos = [];
  List<Map<String, dynamic>> vendas = [];
  List<Map<String, dynamic>> itens = [];
  List<Map<String, dynamic>> parcelas = [];
  final List<int> clienteBatchSizes = [];
  int totalInsertCalls = 0;
  bool failOnProducts = false;

  @override
  Future<List<Map<String, dynamic>>> fetchClientes(String empresaId) async =>
      clientes;

  @override
  Future<List<Map<String, dynamic>>> fetchItensVenda(String empresaId) async =>
      itens;

  @override
  Future<List<Map<String, dynamic>>> fetchParcelas(String empresaId) async =>
      parcelas;

  @override
  Future<List<Map<String, dynamic>>> fetchProdutos(String empresaId) async =>
      produtos;

  @override
  Future<List<Map<String, dynamic>>> fetchVendas(String empresaId) async =>
      vendas;

  @override
  Future<List<Map<String, dynamic>>> insertClientes(
    List<Map<String, dynamic>> payload,
  ) async {
    totalInsertCalls++;
    clienteBatchSizes.add(payload.length);
    return [
      for (final row in payload)
        {'id': 'cliente-${row['legacy_id']}', 'legacy_id': row['legacy_id']},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> insertItensVenda(
    List<Map<String, dynamic>> payload,
  ) async {
    totalInsertCalls++;
    return [
      for (var index = 0; index < payload.length; index++) {'id': 'item-$index'}
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> insertParcelas(
    List<Map<String, dynamic>> payload,
  ) async {
    totalInsertCalls++;
    return [
      for (var index = 0; index < payload.length; index++)
        {'id': 'parcela-$index'}
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> insertProdutos(
    List<Map<String, dynamic>> payload,
  ) async {
    totalInsertCalls++;
    if (failOnProducts) throw StateError('Falha simulada.');
    return [
      for (final row in payload)
        {
          'id': 'produto-${row['nome'].hashCode}',
          'nome': row['nome'],
          'categoria': row['categoria'],
          'fornecedor': row['fornecedor'],
        },
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> insertVendas(
    List<Map<String, dynamic>> payload,
  ) async {
    totalInsertCalls++;
    return [
      for (final row in payload)
        {'id': 'venda-${row['legacy_id']}', 'legacy_id': row['legacy_id']},
    ];
  }
}

/// Totais conferidos por export (SHA-256 do arquivo). Ao trocar o export,
/// adicione a nova entrada depois de auditar os números.
const _expectedPlanByHash = <String, Map<String, int>>{
  '706c96af79da59dc27d2a8945ebc8b423ac9d610a04ad9dad64ccc9758b77c9c': {
    'clientes': 478,
    'produtos': 1685,
    'vendas': 1828,
    'itens': 1828,
    'parcelas': 176,
  },
};
