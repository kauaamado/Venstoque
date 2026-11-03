import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/cutover_report_core.dart';
import '../tool/cutover_report_io.dart';
import '../tool/legacy_migration_core.dart';
import 'support/legacy_fixture.dart';

const _empresaId = '00000000-0000-4000-8000-000000000001';

class _Remote {
  _Remote(this.clientes, this.vendas, this.itens, this.parcelas);

  final List<Map<String, dynamic>> clientes;
  final List<Map<String, dynamic>> vendas;
  final List<Map<String, dynamic>> itens;
  final List<Map<String, dynamic>> parcelas;
}

_Remote _mirror(LegacyMigrationPlan plan) {
  final clientes = [
    for (final c in plan.clientes)
      {...c.toPayload(_empresaId), 'id': 'c-${c.legacyId}', 'deleted_at': null},
  ];
  final vendas = [
    for (final v in plan.vendas)
      {
        ...v.toPayload(
            empresaId: _empresaId, clienteId: 'c-${v.clienteLegacyId}'),
        'id': 'v-${v.legacyId}',
        'deleted_at': null,
      },
  ];
  final itens = [
    for (var i = 0; i < plan.itens.length; i++)
      {
        ...plan.itens[i].toPayload(
            vendaId: 'v-${plan.itens[i].vendaLegacyId}', produtoId: 'p'),
        'id': 'i-$i',
        'deleted_at': null,
      },
  ];
  final parcelas = [
    for (var i = 0; i < plan.parcelas.length; i++)
      {
        ...plan.parcelas[i].toPayload(
          empresaId: _empresaId,
          vendaId: 'v-${plan.parcelas[i].vendaLegacyId}',
        ),
        'id': 'p-$i',
        'deleted_at': null,
      },
  ];
  return _Remote(clientes, vendas, itens, parcelas);
}

CutoverReport _report(LegacyMigrationPlan plan, _Remote r) =>
    buildCutoverReport(
      plan: plan,
      clientes: r.clientes,
      vendas: r.vendas,
      itens: r.itens,
      parcelas: r.parcelas,
    );

void main() {
  late LegacyMigrationPlan plan;
  setUp(() => plan = buildLegacyMigrationPlan(legacySourceFixture()));

  test('remoto espelhando o plano confere', () {
    final report = _report(plan, _mirror(plan));
    expect(report.confere, isTrue);
    expect(report.esperado.toJson(), report.remoto.toJson());
    expect(report.saldos, isNotEmpty);
    expect(report.esperado.aReceberCentavos, greaterThan(0));
  });

  test('parcela remota paga gera divergência no cliente afetado', () {
    final remote = _mirror(plan);
    final original = _report(plan, remote);
    final alvo = plan.parcelas.first;
    final index = plan.parcelas.indexOf(alvo);
    remote.parcelas[index]['status'] = 'pago';
    final report = _report(plan, remote);
    expect(report.remoto.aReceberCentavos,
        lessThan(original.remoto.aReceberCentavos));
    expect(report.confere, isFalse);
    expect(report.saldos.where((s) => !s.confere), isNotEmpty);
  });

  test('venda remota excluída não entra no total', () {
    final remote = _mirror(plan);
    remote.vendas.first['deleted_at'] = '2026-08-05T00:00:00Z';
    final report = _report(plan, remote);
    expect(report.remoto.vendas, plan.vendas.length - 1);
    expect(report.confere, isFalse);
  });

  test('aceita dinheiro remoto como int, double e texto', () {
    final remote = _mirror(plan);
    remote.parcelas.first['valor'] = remote.parcelas.first['valor'].toString();
    expect(_report(plan, remote).confere, isTrue);
    remote.vendas.first['valor_total'] =
        (remote.vendas.first['valor_total'] as num).round() * 1.0;
    final report = _report(plan, remote);
    expect(report.remoto.valorVendidoCentavos, isA<int>());
  });

  test('clientes com mesmo nome e legacy_id diferentes geram duas linhas', () {
    final base = buildLegacyMigrationPlan(legacySourceFixture());
    final plano = LegacyMigrationPlan(
      clientes: [
        for (final c in base.clientes.take(1))
          LegacyMigrationCliente(
            legacyId: 1,
            nome: 'Maria',
            celular: c.celular,
            referencia: '',
            observacoes: '',
          ),
        const LegacyMigrationCliente(
          legacyId: 2,
          nome: 'Maria',
          celular: '',
          referencia: '',
          observacoes: '',
        ),
      ],
      produtos: const [],
      vendas: const [
        LegacyMigrationVenda(
          legacyId: 10,
          clienteLegacyId: 1,
          dataVenda: '2026-08-01T12:00:00.000-03:00',
          valorTotalCentavos: 1000,
          valorEntradaCentavos: 0,
          observacoes: '',
        ),
        LegacyMigrationVenda(
          legacyId: 11,
          clienteLegacyId: 2,
          dataVenda: '2026-08-01T12:00:00.000-03:00',
          valorTotalCentavos: 500,
          valorEntradaCentavos: 0,
          observacoes: '',
        ),
      ],
      itens: const [],
      parcelas: const [
        LegacyMigrationParcela(
          vendaLegacyId: 10,
          valorCentavos: 1000,
          dataVencimento: '2026-09-01',
        ),
        LegacyMigrationParcela(
          vendaLegacyId: 11,
          valorCentavos: 500,
          dataVencimento: '2026-09-01',
        ),
      ],
      warnings: const [],
    );
    final report = _report(plano, _mirror(plano));
    expect(report.confere, isTrue);
    expect(report.saldos.map((s) => s.legacyId), [1, 2]);
    expect(report.saldos.map((s) => s.nome), ['Maria', 'Maria']);
  });

  test('CSV tem BOM, cabeçalho, vírgula decimal e aspas', () {
    const report = CutoverReport(
      esperado: CutoverTotals(
        clientes: 0,
        vendas: 0,
        itens: 0,
        parcelasPendentes: 0,
        valorVendidoCentavos: 0,
        aReceberCentavos: 0,
      ),
      remoto: CutoverTotals(
        clientes: 0,
        vendas: 0,
        itens: 0,
        parcelasPendentes: 0,
        valorVendidoCentavos: 0,
        aReceberCentavos: 0,
      ),
      saldos: [
        CutoverClientBalance(
          legacyId: 7,
          nome: 'Ana; "Dona"',
          esperadoCentavos: 12345,
          remotoCentavos: 12300,
        ),
      ],
    );
    final csv = report.toCsv();
    expect(csv.startsWith('\u{FEFF}legacy_id;cliente;'), isTrue);
    expect(csv, contains('7;"Ana; ""Dona""";123,45;123,00;nao'));
  });

  test('valor monetário remoto nulo lança CutoverReportDataException', () {
    final remote = _mirror(plan);
    remote.parcelas.first['valor'] = null;
    remote.parcelas.first['status'] = 'pendente';
    expect(
      () => _report(plan, remote),
      throwsA(isA<CutoverReportDataException>()),
    );
  });

  test('CSV protege quebras de linha e fórmulas', () {
    CutoverReport com(String nome) => CutoverReport(
          esperado: const CutoverTotals(
            clientes: 0,
            vendas: 0,
            itens: 0,
            parcelasPendentes: 0,
            valorVendidoCentavos: 0,
            aReceberCentavos: 0,
          ),
          remoto: const CutoverTotals(
            clientes: 0,
            vendas: 0,
            itens: 0,
            parcelasPendentes: 0,
            valorVendidoCentavos: 0,
            aReceberCentavos: 0,
          ),
          saldos: [
            CutoverClientBalance(
              legacyId: 1,
              nome: nome,
              esperadoCentavos: 100,
              remotoCentavos: 100,
            ),
          ],
        );
    expect(com('Ana\nSilva').toCsv(), contains('1;"Ana\nSilva";'));
    expect(com('Ana\rSilva').toCsv(), contains('1;"Ana\rSilva";'));
    for (final inicio in ['=', '+', '-', '@']) {
      expect(com('${inicio}cmd').toCsv(), contains("1;'${inicio}cmd;"));
    }
  });

  test('clearCutoverOutputs remove saídas antigas', () async {
    final dir = await Directory.systemTemp.createTemp('cutover_test');
    addTearDown(() => dir.delete(recursive: true));
    await File('${dir.path}/totais.json').writeAsString('{}');
    await File('${dir.path}/saldos_clientes.csv').writeAsString('x');
    await File('${dir.path}/outro.txt').writeAsString('y');
    await clearCutoverOutputs(dir.path);
    expect(File('${dir.path}/totais.json').existsSync(), isFalse);
    expect(File('${dir.path}/saldos_clientes.csv').existsSync(), isFalse);
    expect(File('${dir.path}/outro.txt').existsSync(), isTrue);
  });

  test('writeCutoverOutputs grava arquivos finais sem .tmp', () async {
    final dir = await Directory.systemTemp.createTemp('cutover_test');
    addTearDown(() => dir.delete(recursive: true));
    final report = _report(plan, _mirror(plan));
    await writeCutoverOutputs('${dir.path}/sub', report, report.toJson());
    expect(File('${dir.path}/sub/totais.json').existsSync(), isTrue);
    expect(File('${dir.path}/sub/saldos_clientes.csv').existsSync(), isTrue);
    expect(File('${dir.path}/sub/totais.json.tmp').existsSync(), isFalse);
  });
}
