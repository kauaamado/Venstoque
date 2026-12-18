import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/legacy_migration_core.dart';
import '../tool/legacy_payment_audit_core.dart';
import '../tool/legacy_sales_audit_core.dart';

void main() {
  test('reconstrói cronograma exato sem alterar os centavos', () {
    final fixture = _fixture(
      description: r'Produto parcelado 2x R$ 50,00 10/09/2026 10/10/2026',
      totalCents: 10000,
      receivedCents: 5000,
    );

    final result = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
    );
    final assessment = result.assessments.single;

    expect(assessment.blockers, isEmpty);
    expect(assessment.finalKind, LegacyPaymentKind.parcelado);
    expect(assessment.eligibleForCorrection, isTrue);
    expect(
      assessment.installments.map((item) => item.valueCents),
      [5000, 5000],
    );
    expect(
      assessment.installments.map((item) => item.status),
      ['pago', 'pendente'],
    );
    expect(
      assessment.installments.map((item) => item.dueDate),
      ['2026-09-10', '2026-10-10'],
    );
  });

  test('pagamento parcial que corta parcela permanece para revisão', () {
    final fixture = _fixture(
      description: r'Produto parcelado 2x R$ 50,00 10/09/2026 10/10/2026',
      totalCents: 10000,
      receivedCents: 2500,
    );

    final assessment = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
    ).assessments.single;

    expect(assessment.installments, isEmpty);
    expect(assessment.eligibleForCorrection, isFalse);
    expect(
      assessment.reviewReasons,
      contains('cronograma_nao_fecha_em_centavos'),
    );
  });

  test('padrão Nx ambíguo exige anotação validada', () {
    final fixture = _fixture(
      description: r'Kit com 2x R$ 30,00',
      totalCents: 10000,
      receivedCents: 10000,
    );
    final firstPass = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
    );
    final pending = firstPass.assessments.single;
    expect(pending.needsLlmReview, isTrue);

    final annotation = LegacyLlmAnnotation(
      sourceSha256: fixture.document.sourceSha256,
      recordSha256: pending.recordSha256,
      legacyId: 10,
      authoritative: const {
        'q': 10,
        'A': 1,
        'B': 'Cliente original',
        'C': '21999999999',
        'w_cents': 10000,
        'x_cents': 10000,
        'D_cents': 0,
      },
      paymentKind: LegacyPaymentKind.aVista,
      entryCents: 10000,
      installments: const [],
      evidence: const [
        LegacyPaymentEvidence(field: 'y', quote: r'2x R$ 30,00'),
      ],
      confidence: 'high',
      rationale: 'O trecho descreve quantidade de produto.',
      productSplits: const [
        LegacyProductSplitSuggestion(exactExcerpt: r'2x R$ 30,00'),
      ],
    );
    final validated = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
      llmAnnotations: [annotation],
    ).assessments.single;

    expect(validated.needsLlmReview, isFalse);
    expect(validated.classificationSource, 'llm_validated');
    expect(validated.productSplits, hasLength(1));
  });

  test('anotação de export anterior vale se o registro não mudou', () {
    final fixture = _fixture(
      description: r'Kit com 2x R$ 30,00',
      totalCents: 10000,
      receivedCents: 10000,
    );
    final pending = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
    ).assessments.single;
    final annotation = LegacyLlmAnnotation(
      sourceSha256: 'f' * 64,
      recordSha256: pending.recordSha256,
      legacyId: 10,
      authoritative: const {
        'q': 10,
        'A': 1,
        'B': 'Cliente original',
        'C': '21999999999',
        'w_cents': 10000,
        'x_cents': 10000,
        'D_cents': 0,
      },
      paymentKind: LegacyPaymentKind.aVista,
      entryCents: 10000,
      installments: const [],
      evidence: const [
        LegacyPaymentEvidence(field: 'y', quote: r'2x R$ 30,00'),
      ],
      confidence: 'high',
      rationale: 'O trecho descreve quantidade de produto.',
      productSplits: const [
        LegacyProductSplitSuggestion(exactExcerpt: r'2x R$ 30,00'),
      ],
    );
    final result = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
      llmAnnotations: [annotation],
    ).assessments.single;

    expect(result.classificationSource, 'llm_validated');
  });

  test('anotação é rejeitada quando o registro mudou', () {
    final fixture = _fixture(
      description: r'Kit com 2x R$ 30,00',
      totalCents: 10000,
      receivedCents: 10000,
    );
    final annotation = LegacyLlmAnnotation(
      sourceSha256: 'f' * 64,
      recordSha256: 'e' * 64,
      legacyId: 10,
      authoritative: const {
        'q': 10,
        'A': 1,
        'B': 'Cliente original',
        'C': '21999999999',
        'w_cents': 10000,
        'x_cents': 10000,
        'D_cents': 0,
      },
      paymentKind: LegacyPaymentKind.aVista,
      entryCents: 10000,
      installments: const [],
      evidence: const [
        LegacyPaymentEvidence(field: 'y', quote: r'2x R$ 30,00'),
      ],
      confidence: 'high',
      rationale: 'O trecho descreve quantidade de produto.',
      productSplits: const [
        LegacyProductSplitSuggestion(exactExcerpt: r'2x R$ 30,00'),
      ],
    );
    final result = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
      llmAnnotations: [annotation],
    ).assessments.single;

    expect(
      result.reviewReasons,
      contains('anotacao_llm_rejeitada:record_sha256_divergente'),
    );
  });

  test('rejeita hash, evidência, valor e data inventados pela LLM', () {
    final fixture = _fixture(
      description: r'Produto parcelado 2x R$ 50,00 10/09/2026 10/10/2026',
      totalCents: 10000,
      receivedCents: 0,
    );
    final annotation = LegacyLlmAnnotation(
      sourceSha256: fixture.document.sourceSha256,
      recordSha256: 'hash-inventado',
      legacyId: 10,
      authoritative: const {
        'q': 10,
        'A': 1,
        'B': 'Cliente original',
        'C': '21999999999',
        'w_cents': 10000,
        'x_cents': 0,
        'D_cents': 0,
      },
      paymentKind: LegacyPaymentKind.parcelado,
      entryCents: 0,
      installments: const [
        LegacyInstallmentProposal(
          number: 1,
          valueCents: 4000,
          dueDate: '2026-11-10',
          status: 'pendente',
        ),
        LegacyInstallmentProposal(
          number: 2,
          valueCents: 6000,
          dueDate: '2026-12-10',
          status: 'pendente',
        ),
      ],
      evidence: const [
        LegacyPaymentEvidence(field: 'y', quote: 'trecho inexistente'),
      ],
      confidence: 'high',
      rationale: 'Hipótese inválida para exercitar o bloqueio.',
      productSplits: const [],
    );

    final rejected = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
      llmAnnotations: [annotation],
    ).assessments.single;

    expect(rejected.classificationSource, 'deterministic');
    expect(
      rejected.reviewReasons.join('|'),
      contains('record_sha256_divergente'),
    );
    expect(
      rejected.reviewReasons.join('|'),
      contains('evidencia_nao_encontrada'),
    );
    expect(
      rejected.reviewReasons.join('|'),
      contains('valor_parcela_nao_presente_na_origem'),
    );
    expect(
      rejected.reviewReasons.join('|'),
      contains('data_vencimento_nao_presente_na_origem'),
    );
  });

  test('bloqueia divergência de cliente, produto e um centavo', () {
    final fixture = _fixture(
      description: 'Produto original',
      totalCents: 10000,
      receivedCents: 10000,
    );
    final remote = fixture.remote;
    remote.sales.single['cliente_id'] = _outroClienteId;
    remote.sales.single['valor_total'] = 100.01;
    remote.items.single['produto_id'] = _outroProdutoId;

    final blockers = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: remote,
    ).assessments.single.blockers;

    expect(blockers, contains('cliente_da_venda_nao_corresponde_A'));
    expect(blockers, contains('valor_total_w_divergente'));
    expect(blockers, contains('item_ligado_ao_produto_historico_errado'));
  });

  test('bloqueia venda remota legada que não existe no manifesto', () {
    final fixture = _fixture(
      description: 'Produto original',
      totalCents: 10000,
      receivedCents: 10000,
    );
    fixture.remote.sales.add({
      ...fixture.remote.sales.single,
      'id': '40000000-0000-4000-8000-000000000099',
      'legacy_id': 99,
    });

    final result = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
    );

    expect(
      result.globalBlockers,
      contains('vendas_legadas_remotas_fora_do_manifesto'),
    );
    expect(result.summary['unexpected_remote_legacy_ids'], [99]);
  });

  test('SQL de prévia é transacional, restrito e termina em rollback', () {
    final fixture = _fixture(
      description: r'Produto parcelado 2x R$ 50,00 10/09/2026 10/10/2026',
      totalCents: 10000,
      receivedCents: 5000,
    );
    final result = auditLegacyPayments(
      document: fixture.document,
      empresaId: _empresaId,
      remote: fixture.remote,
    );

    final sql = buildLegacyPaymentCorrectionPreviewSql(result);
    expect(sql.toLowerCase().trim(), endsWith('rollback;'));
    expect(sql, contains('pg_advisory_xact_lock'));
    expect(sql, contains('for update'));
    expect(sql, isNot(contains('update public.clientes')));
    expect(sql, isNot(contains('update public.itens_venda')));
    expect(sql, isNot(contains('update public.produtos')));
  });

  test('dataset integral mantém assinatura e invariantes globais', () {
    final file = File('lib/data/db.json');
    if (!file.existsSync()) return;
    final document = LegacySalesAuditDocument.parse(file.readAsStringSync());
    final result = auditLegacyPayments(
      document: document,
      empresaId: _empresaId,
      remote: const LegacySalesRemoteSnapshot(
        clients: [],
        products: [],
        sales: [],
        items: [],
        installments: [],
      ),
    );

    expect(result.assessments, hasLength(document.sales.length));
    final totalCents = result.summary['total_cents'] as int;
    final receivedCents = result.summary['received_cents'] as int;
    final balanceCents = result.summary['balance_cents'] as int;
    expect(totalCents, greaterThan(0));
    expect(totalCents, receivedCents + balanceCents);
    expect(result.summary['monetary_identity_valid'], isTrue);
    expect(result.summary['classification_coverage_valid'], isTrue);
  });
}

_Fixture _fixture({
  required String description,
  required int totalCents,
  required int receivedCents,
}) {
  final raw = jsonEncode({
    'sales': [
      {
        'u': 2026,
        'v': 1785592800000,
        'w': totalCents / 100,
        'x': receivedCents / 100,
        'y': description,
        'z': 1785585600000,
        'A': 1,
        'B': 'Cliente original',
        'C': '21999999999',
        'D': 0.0,
        'E': '',
        'q': 10,
      },
    ],
    'clients': [
      {
        'a': 1,
        'b': '2026-08-01 10:00:00',
        'c': 'Cliente original',
        'd': '21999999999',
        'e': '',
        'f': 0.0,
        'g': 0.0,
        'h': 0,
      },
    ],
    'products': <Object?>[],
  });
  final document = LegacySalesAuditDocument.parse(raw);
  final productName = description.trim().isEmpty
      ? 'Item legado sem descrição'
      : description.trim();
  final balanceCents = totalCents - receivedCents;
  return _Fixture(
    document: document,
    remote: LegacySalesRemoteSnapshot(
      clients: [
        {
          'id': _clienteId,
          'empresa_id': _empresaId,
          'nome': 'Cliente original',
          'celular': '21999999999',
          'referencia': '',
          'observacoes': '',
          'ativo': true,
          'legacy_id': 1,
        },
      ],
      products: [
        {
          'id': _produtoId,
          'empresa_id': _empresaId,
          'nome': productName,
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
          'data_venda': '2026-08-01T09:00:00-03:00',
          'valor_total': totalCents / 100,
          'valor_entrada': receivedCents / 100,
          'desconto': 0,
          'tipo_pagamento': balanceCents == 0 ? 'a_vista' : 'fiado',
          'observacoes': '',
          'legacy_id': 10,
        },
      ],
      items: [
        {
          'id': _itemId,
          'empresa_id': _empresaId,
          'venda_id': _vendaId,
          'produto_id': _produtoId,
          'quantidade': 1,
          'preco_unitario': totalCents / 100,
          'custo_unitario': 0,
        },
      ],
      installments: balanceCents == 0
          ? const []
          : [
              {
                'id': _parcelaId,
                'empresa_id': _empresaId,
                'venda_id': _vendaId,
                'numero_parcela': 1,
                'valor': balanceCents / 100,
                'data_vencimento': '2026-09-10',
                'data_pagamento': null,
                'status': 'pendente',
              },
            ],
    ),
  );
}

class _Fixture {
  const _Fixture({required this.document, required this.remote});

  final LegacySalesAuditDocument document;
  final LegacySalesRemoteSnapshot remote;
}

const _empresaId = '10000000-0000-4000-8000-000000000001';
const _clienteId = '20000000-0000-4000-8000-000000000001';
const _outroClienteId = '20000000-0000-4000-8000-000000000002';
const _produtoId = '30000000-0000-4000-8000-000000000001';
const _outroProdutoId = '30000000-0000-4000-8000-000000000002';
const _vendaId = '40000000-0000-4000-8000-000000000001';
const _itemId = '50000000-0000-4000-8000-000000000001';
const _parcelaId = '60000000-0000-4000-8000-000000000001';
