import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/legacy_migration_core.dart';
import '../tool/legacy_sales_audit_core.dart';

void main() {
  test('preserva os doze campos e espaços do registro bruto', () {
    final source = _source();
    final document = LegacySalesAuditDocument.parse(jsonEncode(source));

    expect(document.sales, hasLength(1));
    expect(document.sales.single.raw.keys.toSet(), legacySaleKeys);
    expect(document.sales.single.customerName, 'Cliente original ');
    expect(document.sales.single.notes, 'Observação com espaço ');
    expect(
      document.sales.single.findings,
      containsAll([
        'nome_cliente_com_espaco_de_borda',
        'observacao_com_espaco_de_borda',
      ]),
    );
  });

  test('rejeita venda com parâmetro ausente ou adicional', () {
    final missing = _source();
    (missing['sales'] as List).single.remove('u');
    expect(
      () => LegacySalesAuditDocument.parse(jsonEncode(missing)),
      throwsA(isA<LegacySalesAuditException>()),
    );

    final additional = _source();
    (additional['sales'] as List).single['campo_novo'] = true;
    expect(
      () => LegacySalesAuditDocument.parse(jsonEncode(additional)),
      throwsA(isA<LegacySalesAuditException>()),
    );
  });

  test('rejeita raiz divergente e products fora do contrato', () {
    final additionalRoot = _source()..['campo_novo'] = true;
    expect(
      () => LegacySalesAuditDocument.parse(jsonEncode(additionalRoot)),
      throwsA(isA<LegacySalesAuditException>()),
    );

    final invalidProducts = _source()..['products'] = <String, Object?>{};
    expect(
      () => LegacySalesAuditDocument.parse(jsonEncode(invalidProducts)),
      throwsA(isA<LegacySalesAuditException>()),
    );
  });

  test('compara a projeção normalizada sem chamar inferência de dado bruto',
      () {
    final source = _source();
    final document = LegacySalesAuditDocument.parse(jsonEncode(source));
    final sale = document.sales.single;
    final saleDate = brasiliaIsoFromEpochMillis(sale.saleEpoch);
    final createdDate = brasiliaIsoFromEpochMillis(sale.createdEpoch);
    final result = auditLegacySales(
      document: document,
      empresaId: _empresaId,
      remote: LegacySalesRemoteSnapshot(
        clients: [
          {
            'id': _clienteId,
            'empresa_id': _empresaId,
            'nome': 'Cliente original',
            'celular': '',
            'referencia': '',
            'observacoes': '[Legado] Cadastro criado em: 2026-08-01 10:00:00',
            'ativo': true,
            'legacy_id': 1,
          },
        ],
        products: [
          {
            'id': _produtoId,
            'empresa_id': _empresaId,
            'nome': 'Produto original',
            'categoria': legacyMigrationProductCategory,
            'fornecedor': legacyMigrationProductSupplier,
            'preco_custo': 0,
            'valor_venda': 0,
            'quantidade_estoque': 0,
            'ativo': false,
          },
        ],
        sales: [
          {
            'id': _vendaId,
            'empresa_id': _empresaId,
            'cliente_id': _clienteId,
            'data_venda': saleDate,
            'valor_total': 100,
            'valor_entrada': 100,
            'desconto': 0,
            'tipo_pagamento': 'a_vista',
            'observacoes': '[Legado] Criada no sistema em: $createdDate\n'
                'Observação com espaço',
            'legacy_id': 10,
          },
        ],
        items: [
          {
            'id': '50000000-0000-4000-8000-000000000001',
            'empresa_id': _empresaId,
            'venda_id': _vendaId,
            'produto_id': _produtoId,
            'quantidade': 1,
            'preco_unitario': 100,
            'custo_unitario': 0,
          },
        ],
        installments: const [],
      ),
      auditedAt: DateTime.utc(2026, 8, 19),
    );

    expect(result.summary['remote_projection_matches'], 1);
    expect(result.summary['remote_projection_divergences'], 0);
    expect(
      result.fullReport['field_catalog']['B']['normalized_projection'],
      'não persistido para clientes existentes',
    );
  });

  test('confirma a assinatura e os totais do arquivo legado local', () {
    final file = File('lib/data/db.json');
    if (!file.existsSync()) return;

    final document = LegacySalesAuditDocument.parse(file.readAsStringSync());
    final result = auditLegacySales(
      document: document,
      empresaId: _empresaId,
      auditedAt: DateTime.utc(2026, 8, 19),
    );

    expect(
      document.sourceSha256,
      '2bbad2f63b6c0549eaaa71fd79db87355cdf43c96c8196d3d3367c443faa775d',
    );
    expect(result.summary['sales_count'], 1566);
    expect(result.summary['legacy_id_unique_count'], 1566);
    expect(result.summary['total_cents'], 30814080);
    expect(result.summary['received_cents'], 27659040);
    expect(result.summary['balance_cents'], 3155040);
    expect(result.summary['cost_cents'], 0);
    expect(result.summary['finding_counts'], {
      'ano_u_diverge_ano_z_utc': 2,
      'cliente_sintetico_consumidor_final': 2,
      'descricao_vazia': 1,
      'nome_cliente_com_espaco_de_borda': 538,
      'nome_cliente_divergente': 13,
      'observacao_com_espaco_de_borda': 1,
      'parcelamento_requer_revisao_manual': 152,
      'timestamp_v_anterior_z': 13,
    });
    expect(result.installmentRows, hasLength(152));
  });
}

Map<String, dynamic> _source() {
  final saleDate = DateTime.utc(2026, 8, 1, 12).millisecondsSinceEpoch;
  return {
    'sales': [
      {
        'u': 2026,
        'v': saleDate + const Duration(hours: 2).inMilliseconds,
        'w': 100.0,
        'x': 100.0,
        'y': 'Produto original',
        'z': saleDate,
        'A': 1,
        'B': 'Cliente original ',
        'C': '',
        'D': 0.0,
        'E': 'Observação com espaço ',
        'q': 10,
      },
    ],
    'clients': [
      {
        'a': 1,
        'b': '2026-08-01 10:00:00',
        'c': 'Cliente original',
        'd': '',
        'e': '',
        'f': 0.0,
        'g': 0.0,
        'h': 0,
      },
    ],
    'products': <Object?>[],
  };
}

const _empresaId = '10000000-0000-4000-8000-000000000001';
const _clienteId = '20000000-0000-4000-8000-000000000001';
const _produtoId = '30000000-0000-4000-8000-000000000001';
const _vendaId = '40000000-0000-4000-8000-000000000001';
