import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'legacy_migration_core.dart';
import 'legacy_sales_audit_core.dart';

const _legacyProductCategory = 'Histórico legado';
const _legacyProductSupplier = '__migracao_legado_v1__';

enum LegacyPaymentKind {
  aVista('a_vista'),
  fiado('fiado'),
  parcelado('parcelado'),
  revisaoManual('revisao_manual');

  const LegacyPaymentKind(this.databaseValue);

  final String databaseValue;

  static LegacyPaymentKind parse(Object? value) {
    return values.firstWhere(
      (kind) => kind.databaseValue == value,
      orElse: () => revisaoManual,
    );
  }
}

class LegacyPaymentEvidence {
  const LegacyPaymentEvidence({required this.field, required this.quote});

  final String field;
  final String quote;

  Map<String, dynamic> toMap() => {'field': field, 'quote': quote};
}

class LegacyInstallmentProposal {
  const LegacyInstallmentProposal({
    required this.number,
    required this.valueCents,
    required this.dueDate,
    required this.status,
  });

  final int number;
  final int valueCents;
  final String dueDate;
  final String status;

  Map<String, dynamic> toMap() => {
        'numero_parcela': number,
        'valor_cents': valueCents,
        'data_vencimento': dueDate,
        'data_pagamento': null,
        'status': status,
      };
}

class LegacyProductSplitSuggestion {
  const LegacyProductSplitSuggestion({
    required this.exactExcerpt,
    this.valueCents,
  });

  final String exactExcerpt;
  final int? valueCents;

  Map<String, dynamic> toMap() => {
        'exact_excerpt': exactExcerpt,
        'value_cents': valueCents,
      };
}

class LegacyLlmAnnotation {
  const LegacyLlmAnnotation({
    required this.sourceSha256,
    required this.recordSha256,
    required this.legacyId,
    required this.authoritative,
    required this.paymentKind,
    required this.entryCents,
    required this.installments,
    required this.evidence,
    required this.confidence,
    required this.rationale,
    required this.productSplits,
  });

  factory LegacyLlmAnnotation.fromMap(Map<String, dynamic> map) {
    final installments = _requiredMapList(map['installments'], 'installments')
        .map(
          (item) => LegacyInstallmentProposal(
            number: _requiredInteger(item['numero_parcela'], 'numero_parcela'),
            valueCents: _requiredInteger(item['valor_cents'], 'valor_cents'),
            dueDate: _requiredText(item['data_vencimento'], 'data_vencimento'),
            status: _requiredText(item['status'], 'status'),
          ),
        )
        .toList(growable: false);
    final evidence = _requiredMapList(map['evidence'], 'evidence')
        .map(
          (item) => LegacyPaymentEvidence(
            field: _requiredText(item['field'], 'field'),
            quote: _requiredText(item['quote'], 'quote'),
          ),
        )
        .toList(growable: false);
    final productSplits = _requiredMapList(
      map['product_splits'],
      'product_splits',
    )
        .map(
          (item) => LegacyProductSplitSuggestion(
            exactExcerpt: _requiredText(item['exact_excerpt'], 'exact_excerpt'),
            valueCents: item['value_cents'] == null
                ? null
                : _requiredInteger(item['value_cents'], 'value_cents'),
          ),
        )
        .toList(growable: false);

    return LegacyLlmAnnotation(
      sourceSha256: _requiredText(map['source_sha256'], 'source_sha256'),
      recordSha256: _requiredText(map['record_sha256'], 'record_sha256'),
      legacyId: _requiredInteger(map['legacy_id'], 'legacy_id'),
      authoritative: Map<String, dynamic>.from(
        _requiredMap(map['authoritative'], 'authoritative'),
      ),
      paymentKind: LegacyPaymentKind.parse(map['payment_type']),
      entryCents: map['entry_cents'] == null
          ? null
          : _requiredInteger(map['entry_cents'], 'entry_cents'),
      installments: installments,
      evidence: evidence,
      confidence: _requiredText(map['confidence'], 'confidence'),
      rationale: _requiredText(map['rationale'], 'rationale'),
      productSplits: productSplits,
    );
  }

  final String sourceSha256;
  final String recordSha256;
  final int legacyId;
  final Map<String, dynamic> authoritative;
  final LegacyPaymentKind paymentKind;
  final int? entryCents;
  final List<LegacyInstallmentProposal> installments;
  final List<LegacyPaymentEvidence> evidence;
  final String confidence;
  final String rationale;
  final List<LegacyProductSplitSuggestion> productSplits;

  Map<String, dynamic> toMap() => {
        'source_sha256': sourceSha256,
        'record_sha256': recordSha256,
        'legacy_id': legacyId,
        'authoritative': authoritative,
        'payment_type': paymentKind.databaseValue,
        'entry_cents': entryCents,
        'installments': installments.map((item) => item.toMap()).toList(),
        'evidence': evidence.map((item) => item.toMap()).toList(),
        'confidence': confidence,
        'rationale': rationale,
        'product_splits': productSplits.map((item) => item.toMap()).toList(),
      };
}

class LegacyPaymentAssessment {
  const LegacyPaymentAssessment({
    required this.sourceIndex,
    required this.legacyId,
    required this.recordSha256,
    required this.raw,
    required this.deterministicKind,
    required this.finalKind,
    required this.classificationSource,
    required this.confidence,
    required this.evidence,
    required this.entryCents,
    required this.installments,
    required this.productSplits,
    required this.needsLlmReview,
    required this.eligibleForCorrection,
    required this.blockers,
    required this.reviewReasons,
    required this.remoteSaleId,
    required this.remoteClientId,
    required this.remoteProductId,
  });

  final int sourceIndex;
  final int legacyId;
  final String recordSha256;
  final Map<String, dynamic> raw;
  final LegacyPaymentKind deterministicKind;
  final LegacyPaymentKind finalKind;
  final String classificationSource;
  final String confidence;
  final List<LegacyPaymentEvidence> evidence;
  final int? entryCents;
  final List<LegacyInstallmentProposal> installments;
  final List<LegacyProductSplitSuggestion> productSplits;
  final bool needsLlmReview;
  final bool eligibleForCorrection;
  final List<String> blockers;
  final List<String> reviewReasons;
  final String? remoteSaleId;
  final String? remoteClientId;
  final String? remoteProductId;

  Map<String, dynamic> toMap() => {
        'source_index': sourceIndex,
        'legacy_id': legacyId,
        'record_sha256': recordSha256,
        'raw': raw,
        'deterministic_payment_type': deterministicKind.databaseValue,
        'final_payment_type': finalKind.databaseValue,
        'classification_source': classificationSource,
        'confidence': confidence,
        'evidence': evidence.map((item) => item.toMap()).toList(),
        'entry_cents': entryCents,
        'installments': installments.map((item) => item.toMap()).toList(),
        'product_splits': productSplits.map((item) => item.toMap()).toList(),
        'needs_llm_review': needsLlmReview,
        'eligible_for_correction': eligibleForCorrection,
        'blockers': blockers,
        'review_reasons': reviewReasons,
        'remote': {
          'sale_id': remoteSaleId,
          'client_id': remoteClientId,
          'product_id': remoteProductId,
        },
      };
}

class LegacyPaymentAuditResult {
  const LegacyPaymentAuditResult({
    required this.sourceSha256,
    required this.empresaId,
    required this.assessments,
    required this.summary,
    required this.globalBlockers,
  });

  final String sourceSha256;
  final String empresaId;
  final List<LegacyPaymentAssessment> assessments;
  final Map<String, dynamic> summary;
  final List<String> globalBlockers;

  List<LegacyPaymentAssessment> get llmReviewQueue => assessments
      .where((assessment) => assessment.needsLlmReview)
      .toList(growable: false);

  List<LegacyPaymentAssessment> get correctionProposals => assessments
      .where((assessment) => assessment.eligibleForCorrection)
      .toList(growable: false);
}

LegacyPaymentAuditResult auditLegacyPayments({
  required LegacySalesAuditDocument document,
  required String empresaId,
  required LegacySalesRemoteSnapshot remote,
  List<LegacyLlmAnnotation> llmAnnotations = const [],
}) {
  final migrationPlan = buildLegacyMigrationPlan(document.source);
  final projectedSales = {
    for (final sale in migrationPlan.vendas) sale.legacyId: sale,
  };
  final remoteIndex = _PaymentRemoteIndex(remote);
  final annotationsByLegacyId = <int, LegacyLlmAnnotation>{};
  final duplicateAnnotations = <int>{};
  for (final annotation in llmAnnotations) {
    if (annotationsByLegacyId.containsKey(annotation.legacyId)) {
      duplicateAnnotations.add(annotation.legacyId);
    } else {
      annotationsByLegacyId[annotation.legacyId] = annotation;
    }
  }

  final assessments = <LegacyPaymentAssessment>[];
  var totalCents = 0;
  var receivedCents = 0;
  var costCents = 0;
  for (final sale in document.sales) {
    totalCents += sale.totalCents;
    receivedCents += sale.receivedCents;
    costCents += sale.costCents;
    final deterministic = _parseDeterministicPayment(sale);
    final blockers = <String>[];
    final reviewReasons = <String>[...deterministic.reviewReasons];
    if (sale.findings.contains('nome_cliente_divergente')) {
      blockers.add('cliente_A_diverge_nome_historico_B');
    }
    if (sale.description.isEmpty) {
      blockers.add('descricao_produto_vazia');
    }
    if (sale.findings.contains('cliente_sintetico_consumidor_final')) {
      reviewReasons.add('consumidor_final_previamente_identificado');
    }

    final projection = projectedSales[sale.legacyId];
    final remoteCheck = remoteIndex.checkSale(
      source: sale,
      projection: projection,
      empresaId: empresaId,
    );
    blockers.addAll(remoteCheck.blockers);

    var finalKind = deterministic.kind;
    var classificationSource = 'deterministic';
    var confidence = deterministic.confidence;
    var evidence = deterministic.evidence;
    var entryCents = deterministic.entryCents;
    var installments = deterministic.installments;
    var productSplits = const <LegacyProductSplitSuggestion>[];
    var needsLlmReview = deterministic.needsLlmReview;

    final annotation = annotationsByLegacyId[sale.legacyId];
    if (duplicateAnnotations.contains(sale.legacyId)) {
      reviewReasons.add('anotacao_llm_duplicada');
    } else if (annotation != null) {
      final validation = _validateLlmAnnotation(
        document: document,
        sale: sale,
        annotation: annotation,
      );
      if (validation.errors.isEmpty) {
        finalKind = annotation.paymentKind;
        classificationSource = 'llm_validated';
        confidence = annotation.confidence;
        evidence = annotation.evidence;
        entryCents = annotation.entryCents;
        installments = validation.installments;
        productSplits = annotation.productSplits;
        needsLlmReview =
            annotation.paymentKind == LegacyPaymentKind.revisaoManual;
        if (needsLlmReview) {
          reviewReasons.add('llm_mantem_revisao_humana');
        }
      } else {
        reviewReasons.addAll(
          validation.errors.map((error) => 'anotacao_llm_rejeitada:$error'),
        );
      }
    }

    final scheduleValidation = _validateSchedule(
      kind: finalKind,
      totalCents: sale.totalCents,
      receivedCents: sale.receivedCents,
      entryCents: entryCents,
      installments: installments,
    );
    if (scheduleValidation.errors.isNotEmpty) {
      reviewReasons.addAll(scheduleValidation.errors);
    }
    final eligibleForCorrection = blockers.isEmpty &&
        !needsLlmReview &&
        finalKind == LegacyPaymentKind.parcelado &&
        scheduleValidation.errors.isEmpty &&
        installments.length >= 2;

    assessments.add(
      LegacyPaymentAssessment(
        sourceIndex: sale.sourceIndex,
        legacyId: sale.legacyId,
        recordSha256: legacySaleRecordSha256(sale),
        raw: sale.raw,
        deterministicKind: deterministic.kind,
        finalKind: finalKind,
        classificationSource: classificationSource,
        confidence: confidence,
        evidence: List.unmodifiable(evidence),
        entryCents: entryCents,
        installments: List.unmodifiable(installments),
        productSplits: List.unmodifiable(productSplits),
        needsLlmReview: needsLlmReview,
        eligibleForCorrection: eligibleForCorrection,
        blockers: List.unmodifiable(blockers.toSet()),
        reviewReasons: List.unmodifiable(reviewReasons.toSet()),
        remoteSaleId: remoteCheck.saleId,
        remoteClientId: remoteCheck.clientId,
        remoteProductId: remoteCheck.productId,
      ),
    );
  }

  final kindCounts = <String, int>{};
  final sourceCounts = <String, int>{};
  for (final assessment in assessments) {
    kindCounts[assessment.finalKind.databaseValue] =
        (kindCounts[assessment.finalKind.databaseValue] ?? 0) + 1;
    sourceCounts[assessment.classificationSource] =
        (sourceCounts[assessment.classificationSource] ?? 0) + 1;
  }
  final blockerCount =
      assessments.where((assessment) => assessment.blockers.isNotEmpty).length;
  final sourceLegacyIds = document.sales.map((sale) => sale.legacyId).toSet();
  final remoteLegacyIdCounts = <int, int>{};
  for (final sale in remote.sales) {
    if (_text(sale['empresa_id']) != empresaId) continue;
    final legacyId = _nullableRemoteInteger(sale['legacy_id']);
    if (legacyId == null) continue;
    remoteLegacyIdCounts[legacyId] = (remoteLegacyIdCounts[legacyId] ?? 0) + 1;
  }
  final unexpectedRemoteLegacyIds = remoteLegacyIdCounts.keys
      .where((legacyId) => !sourceLegacyIds.contains(legacyId))
      .toList()
    ..sort();
  final duplicatedRemoteLegacyIds = remoteLegacyIdCounts.entries
      .where((entry) => entry.value > 1)
      .map((entry) => entry.key)
      .toList()
    ..sort();
  final globalBlockers = <String>[
    if (unexpectedRemoteLegacyIds.isNotEmpty)
      'vendas_legadas_remotas_fora_do_manifesto',
    if (duplicatedRemoteLegacyIds.isNotEmpty)
      'legacy_id_remoto_duplicado_globalmente',
    if (remoteLegacyIdCounts.length != sourceLegacyIds.length)
      'quantidade_vendas_legadas_remotas_divergente',
  ];

  return LegacyPaymentAuditResult(
    sourceSha256: document.sourceSha256,
    empresaId: empresaId,
    assessments: List.unmodifiable(assessments),
    globalBlockers: List.unmodifiable(globalBlockers),
    summary: {
      'schema_version': 1,
      'source_sha256': document.sourceSha256,
      'sales_count': assessments.length,
      'total_cents': totalCents,
      'received_cents': receivedCents,
      'balance_cents': totalCents - receivedCents,
      'cost_cents': costCents,
      'monetary_identity_valid':
          totalCents == receivedCents + (totalCents - receivedCents),
      'payment_type_counts': kindCounts,
      'classification_coverage_valid':
          kindCounts.values.fold<int>(0, (sum, count) => sum + count) ==
              assessments.length,
      'classification_source_counts': sourceCounts,
      'llm_review_count':
          assessments.where((assessment) => assessment.needsLlmReview).length,
      'llm_annotation_count': llmAnnotations.length,
      'blocking_sales_count': blockerCount,
      'global_blockers': globalBlockers,
      'blocking_condition_count': blockerCount + globalBlockers.length,
      'remote_legacy_sale_count':
          remoteLegacyIdCounts.values.fold<int>(0, (sum, count) => sum + count),
      'unexpected_remote_legacy_ids': unexpectedRemoteLegacyIds,
      'duplicated_remote_legacy_ids': duplicatedRemoteLegacyIds,
      'eligible_for_correction_count': assessments
          .where((assessment) => assessment.eligibleForCorrection)
          .length,
    },
  );
}

String legacySaleRecordSha256(LegacySalesAuditSale sale) =>
    sha256.convert(utf8.encode(jsonEncode(sale.raw))).toString();

List<LegacyLlmAnnotation> parseLegacyLlmAnnotations(Object? decoded) {
  if (decoded is! Map || decoded['annotations'] is! List) {
    throw const LegacySalesAuditException(
      'O arquivo de anotações LLM deve conter a lista annotations.',
    );
  }
  return (decoded['annotations'] as List)
      .map(
        (item) => LegacyLlmAnnotation.fromMap(
          Map<String, dynamic>.from(_requiredMap(item, 'annotation')),
        ),
      )
      .toList(growable: false);
}

Map<String, dynamic> buildLegacyLlmReviewBatch(
  LegacyPaymentAuditResult result,
  List<LegacyPaymentAssessment> assessments,
) {
  return {
    'schema_version': 1,
    'source_sha256': result.sourceSha256,
    'instructions': {
      'authoritative_fields': ['q', 'A', 'B', 'C', 'w', 'x', 'D'],
      'allowed_payment_types': [
        'a_vista',
        'fiado',
        'parcelado',
        'revisao_manual',
      ],
      'rule': 'Não altere campos autoritativos. Toda evidência deve ser uma '
          'substring exata de y ou E. Valores e datas não podem ser '
          'inventados. Sugestões de divisão de produtos ficam somente no '
          'relatório e nunca entram no SQL.',
    },
    'records': assessments
        .map(
          (assessment) => {
            'source_sha256': result.sourceSha256,
            'record_sha256': assessment.recordSha256,
            'legacy_id': assessment.legacyId,
            'raw': assessment.raw,
            'deterministic_payment_type':
                assessment.deterministicKind.databaseValue,
            'deterministic_evidence':
                assessment.evidence.map((item) => item.toMap()).toList(),
            'review_reasons': assessment.reviewReasons,
          },
        )
        .toList(),
  };
}

String buildLegacyPaymentCorrectionPreviewSql(
  LegacyPaymentAuditResult result,
) {
  final proposals = result.correctionProposals
      .map(
        (assessment) => {
          'legacy_id': assessment.legacyId,
          'tipo_pagamento': assessment.finalKind.databaseValue,
          'valor_entrada_cents': assessment.entryCents ?? 0,
          'parcelas': assessment.installments
              .map((installment) => installment.toMap())
              .toList(),
        },
      )
      .toList();
  final payload = jsonEncode(proposals);
  final expectedSales = result.summary['sales_count'];
  final expectedTotal = result.summary['total_cents'];
  final expectedReceived = result.summary['received_cents'];
  final expectedBalance = result.summary['balance_cents'];
  final expectedCost = result.summary['cost_cents'];
  final blockers = result.summary['blocking_condition_count'];

  return '''-- PRÉVIA SOMENTE: este arquivo sempre termina em ROLLBACK.
-- Fonte SHA-256: ${result.sourceSha256}
begin;
set local lock_timeout = '5s';
set local statement_timeout = '30s';
select pg_advisory_xact_lock(hashtext('venstoque_legacy_payment_preview'));

create temp table legacy_payment_proposals (
  legacy_id integer primary key,
  tipo_pagamento text not null,
  valor_entrada_cents bigint not null,
  parcelas jsonb not null
) on commit drop;

insert into legacy_payment_proposals (
  legacy_id, tipo_pagamento, valor_entrada_cents, parcelas
)
select
  proposal.legacy_id,
  proposal.tipo_pagamento,
  proposal.valor_entrada_cents,
  proposal.parcelas
from jsonb_to_recordset(\$legacy\$$payload\$legacy\$::jsonb) as proposal(
  legacy_id integer,
  tipo_pagamento text,
  valor_entrada_cents bigint,
  parcelas jsonb
);

do \$validation\$
declare
  actual_sales bigint;
  actual_total bigint;
  actual_received bigint;
  actual_balance bigint;
  actual_cost bigint;
begin
  if $blockers <> 0 then
    raise exception 'Existem % vendas bloqueadas no relatório.', $blockers;
  end if;

  select
    count(*),
    coalesce(sum(round(v.valor_total * 100)), 0),
    coalesce(sum(round(v.valor_entrada * 100)), 0)
      + coalesce(sum((
          select sum(round(p.valor * 100))
          from public.parcelas p
          where p.venda_id = v.id and p.status = 'pago'
        )), 0),
    coalesce(sum((
      select sum(round(p.valor * 100))
      from public.parcelas p
      where p.venda_id = v.id and p.status <> 'pago'
    )), 0),
    coalesce(sum((
      select sum(round(i.custo_unitario * i.quantidade * 100))
      from public.itens_venda i
      where i.venda_id = v.id
    )), 0)
  into actual_sales, actual_total, actual_received, actual_balance, actual_cost
  from public.vendas v
  where v.empresa_id = '${result.empresaId}'::uuid
    and v.legacy_id is not null;

  if actual_sales <> $expectedSales
      or actual_total <> $expectedTotal
      or actual_received <> $expectedReceived
      or actual_balance <> $expectedBalance
      or actual_cost <> $expectedCost then
    raise exception 'O estado inicial não corresponde ao relatório auditado.';
  end if;
end
\$validation\$;

select v.id
from public.vendas v
join legacy_payment_proposals proposal on proposal.legacy_id = v.legacy_id
where v.empresa_id = '${result.empresaId}'::uuid
order by v.legacy_id
for update;

delete from public.parcelas p
using public.vendas v, legacy_payment_proposals proposal
where p.venda_id = v.id
  and v.empresa_id = '${result.empresaId}'::uuid
  and v.legacy_id = proposal.legacy_id;

update public.vendas v
set tipo_pagamento = proposal.tipo_pagamento,
    valor_entrada = proposal.valor_entrada_cents::numeric / 100
from legacy_payment_proposals proposal
where v.empresa_id = '${result.empresaId}'::uuid
  and v.legacy_id = proposal.legacy_id;

insert into public.parcelas (
  empresa_id, venda_id, numero_parcela, valor,
  data_vencimento, data_pagamento, status
)
select
  v.empresa_id,
  v.id,
  installment.numero_parcela,
  installment.valor_cents::numeric / 100,
  installment.data_vencimento,
  null,
  installment.status
from legacy_payment_proposals proposal
join public.vendas v
  on v.empresa_id = '${result.empresaId}'::uuid
  and v.legacy_id = proposal.legacy_id
cross join lateral jsonb_to_recordset(proposal.parcelas) as installment(
  numero_parcela integer,
  valor_cents bigint,
  data_vencimento date,
  data_pagamento timestamptz,
  status text
)
order by proposal.legacy_id, installment.numero_parcela;

do \$validation\$
declare
  actual_total bigint;
  actual_received bigint;
  actual_balance bigint;
begin
  select
    coalesce(sum(round(v.valor_total * 100)), 0),
    coalesce(sum(round(v.valor_entrada * 100)), 0)
      + coalesce(sum((
          select sum(round(p.valor * 100))
          from public.parcelas p
          where p.venda_id = v.id and p.status = 'pago'
        )), 0),
    coalesce(sum((
      select sum(round(p.valor * 100))
      from public.parcelas p
      where p.venda_id = v.id and p.status <> 'pago'
    )), 0)
  into actual_total, actual_received, actual_balance
  from public.vendas v
  where v.empresa_id = '${result.empresaId}'::uuid
    and v.legacy_id is not null;

  if actual_total <> $expectedTotal
      or actual_received <> $expectedReceived
      or actual_balance <> $expectedBalance
      or actual_received + actual_balance <> actual_total then
    raise exception 'A simulação violou a integridade monetária.';
  end if;
end
\$validation\$;

select
  count(*) as propostas_simuladas,
  $expectedTotal::bigint as total_cents,
  $expectedReceived::bigint as received_cents,
  $expectedBalance::bigint as balance_cents;

rollback;
''';
}

class _DeterministicPaymentParse {
  const _DeterministicPaymentParse({
    required this.kind,
    required this.confidence,
    required this.evidence,
    required this.entryCents,
    required this.installments,
    required this.needsLlmReview,
    required this.reviewReasons,
  });

  final LegacyPaymentKind kind;
  final String confidence;
  final List<LegacyPaymentEvidence> evidence;
  final int? entryCents;
  final List<LegacyInstallmentProposal> installments;
  final bool needsLlmReview;
  final List<String> reviewReasons;
}

_DeterministicPaymentParse _parseDeterministicPayment(
  LegacySalesAuditSale sale,
) {
  final searchable = '${sale.description}\n${sale.notes}';
  final evidence = <LegacyPaymentEvidence>[];
  final reviewReasons = <String>[];
  final schedules = <_CountAmountMatch>[];
  for (final match in _countAmountPattern.allMatches(searchable)) {
    final count = int.parse(match.group(1)!);
    final amountCents = _parseBrazilianMoney(match.group(2)!);
    if (count < 2 || count > 24 || amountCents <= 0) continue;
    schedules.add(
      _CountAmountMatch(
        count: count,
        amountCents: amountCents,
        quote: match.group(0)!,
      ),
    );
  }
  final dates = _extractCivilDates(searchable);
  final parcelMatch = _parcelWordPattern.firstMatch(searchable);
  final creditMatch = _creditHintPattern.firstMatch(searchable);
  final entryMatches = _entryPattern
      .allMatches(searchable)
      .map(
        (match) => _EntryMatch(
          valueCents: _parseBrazilianMoney(match.group(1)!),
          quote: match.group(0)!,
        ),
      )
      .where((match) => match.valueCents >= 0)
      .toList();
  final uniqueEntryValues =
      entryMatches.map((match) => match.valueCents).toSet();
  final entryCents = uniqueEntryValues.length == 1
      ? uniqueEntryValues.single
      : uniqueEntryValues.isEmpty
          ? 0
          : null;
  if (uniqueEntryValues.length > 1) {
    reviewReasons.add('multiplas_entradas_divergentes');
  }

  final balanceCents = sale.balanceCents;
  final arithmeticSchedules = schedules.where((schedule) {
    final scheduled = schedule.count * schedule.amountCents;
    return scheduled == sale.totalCents ||
        (balanceCents > 0 && scheduled == balanceCents) ||
        (entryCents != null && entryCents + scheduled == sale.totalCents);
  }).toList();
  final dateSchedules =
      schedules.where((schedule) => dates.length == schedule.count).toList();
  final strongSchedules = {
    ...arithmeticSchedules,
    ...dateSchedules,
    if (parcelMatch != null && schedules.length == 1) schedules.single,
  }.toList();

  LegacyPaymentKind kind;
  var needsLlmReview = false;
  String confidence;
  _CountAmountMatch? selectedSchedule;
  if (strongSchedules.length == 1) {
    kind = LegacyPaymentKind.parcelado;
    selectedSchedule = strongSchedules.single;
    confidence = 'high';
  } else if (strongSchedules.length > 1) {
    kind = LegacyPaymentKind.revisaoManual;
    needsLlmReview = true;
    confidence = 'low';
    reviewReasons.add('multiplos_cronogramas_plausiveis');
  } else if (parcelMatch != null || dates.length >= 2) {
    kind = LegacyPaymentKind.parcelado;
    confidence = 'medium';
    reviewReasons.add('parcelamento_sem_cronograma_completo');
  } else if (schedules.isNotEmpty) {
    kind = LegacyPaymentKind.revisaoManual;
    needsLlmReview = true;
    confidence = 'low';
    reviewReasons.add('padrao_Nx_pode_ser_quantidade_de_produto');
  } else if (sale.balanceCents > 0 ||
      creditMatch != null ||
      dates.length == 1) {
    kind = LegacyPaymentKind.fiado;
    confidence = sale.balanceCents > 0 ? 'high' : 'medium';
  } else {
    kind = LegacyPaymentKind.aVista;
    confidence = 'high';
  }

  if (selectedSchedule != null) {
    evidence.add(
      LegacyPaymentEvidence(field: 'y/E', quote: selectedSchedule.quote),
    );
  }
  if (parcelMatch != null) {
    evidence.add(
      LegacyPaymentEvidence(field: 'y/E', quote: parcelMatch.group(0)!),
    );
  }
  if (creditMatch != null && kind == LegacyPaymentKind.fiado) {
    evidence.add(
      LegacyPaymentEvidence(field: 'y/E', quote: creditMatch.group(0)!),
    );
  }
  for (final entry in entryMatches) {
    evidence.add(LegacyPaymentEvidence(field: 'y/E', quote: entry.quote));
  }
  if (selectedSchedule != null && dates.length == selectedSchedule.count) {
    evidence.addAll(
      dates.map(
        (date) => LegacyPaymentEvidence(field: 'y/E', quote: date.quote),
      ),
    );
  }

  var installments = const <LegacyInstallmentProposal>[];
  if (kind == LegacyPaymentKind.parcelado &&
      selectedSchedule != null &&
      dates.length == selectedSchedule.count &&
      entryCents != null) {
    if (dates.any((date) => !_isPlausibleDueDate(sale, date.value))) {
      reviewReasons.add('data_vencimento_fora_da_janela_segura');
    } else {
      installments = _buildEqualInstallments(
        totalCents: sale.totalCents,
        receivedCents: sale.receivedCents,
        entryCents: entryCents,
        schedule: selectedSchedule,
        dates: dates,
      );
    }
    if (installments.isEmpty &&
        !reviewReasons.contains('data_vencimento_fora_da_janela_segura')) {
      reviewReasons.add('cronograma_nao_fecha_em_centavos');
    }
  }

  return _DeterministicPaymentParse(
    kind: kind,
    confidence: confidence,
    evidence: List.unmodifiable(evidence),
    entryCents: kind == LegacyPaymentKind.aVista ? sale.totalCents : entryCents,
    installments: installments,
    needsLlmReview: needsLlmReview,
    reviewReasons: List.unmodifiable(reviewReasons),
  );
}

List<LegacyInstallmentProposal> _buildEqualInstallments({
  required int totalCents,
  required int receivedCents,
  required int entryCents,
  required _CountAmountMatch schedule,
  required List<_CivilDateMatch> dates,
}) {
  if (entryCents < 0 || entryCents > receivedCents) return const [];
  if (entryCents + schedule.count * schedule.amountCents != totalCents) {
    return const [];
  }
  if (!_strictlyIncreasing(dates.map((date) => date.value).toList())) {
    return const [];
  }
  var paidBudget = receivedCents - entryCents;
  final result = <LegacyInstallmentProposal>[];
  for (var index = 0; index < schedule.count; index++) {
    String status;
    if (paidBudget >= schedule.amountCents) {
      status = 'pago';
      paidBudget -= schedule.amountCents;
    } else if (paidBudget == 0) {
      status = 'pendente';
    } else {
      return const [];
    }
    result.add(
      LegacyInstallmentProposal(
        number: index + 1,
        valueCents: schedule.amountCents,
        dueDate: dates[index].isoDate,
        status: status,
      ),
    );
  }
  return paidBudget == 0 ? result : const [];
}

class _LlmValidation {
  const _LlmValidation({required this.errors, required this.installments});

  final List<String> errors;
  final List<LegacyInstallmentProposal> installments;
}

_LlmValidation _validateLlmAnnotation({
  required LegacySalesAuditDocument document,
  required LegacySalesAuditSale sale,
  required LegacyLlmAnnotation annotation,
}) {
  final errors = <String>[];
  if (annotation.sourceSha256 != document.sourceSha256) {
    errors.add('source_sha256_divergente');
  }
  if (annotation.recordSha256 != legacySaleRecordSha256(sale)) {
    errors.add('record_sha256_divergente');
  }
  if (annotation.legacyId != sale.legacyId) {
    errors.add('legacy_id_divergente');
  }
  final expectedAuthoritative = {
    'q': sale.legacyId,
    'A': sale.clientLegacyId,
    'B': sale.customerName,
    'C': sale.customerPhone,
    'w_cents': sale.totalCents,
    'x_cents': sale.receivedCents,
    'D_cents': sale.costCents,
  };
  for (final entry in expectedAuthoritative.entries) {
    if (annotation.authoritative[entry.key] != entry.value) {
      errors.add('campo_autoritativo_${entry.key}_divergente');
    }
  }
  for (final evidence in annotation.evidence) {
    final source = evidence.field == 'y'
        ? sale.description
        : evidence.field == 'E'
            ? sale.notes
            : '${sale.description}\n${sale.notes}';
    if (evidence.quote.isEmpty || !source.contains(evidence.quote)) {
      errors.add('evidencia_nao_encontrada');
    }
  }
  for (final split in annotation.productSplits) {
    if (split.exactExcerpt.isEmpty ||
        !sale.description.contains(split.exactExcerpt)) {
      errors.add('divisao_produto_nao_e_substring_de_y');
    }
  }
  if (annotation.evidence.isEmpty) {
    errors.add('evidencia_obrigatoria_ausente');
  }
  final sourceMoneyCents = _sourceMoneyCents(sale);
  final sourceDates = _extractCivilDates(
    '${sale.description}\n${sale.notes}',
  ).map((date) => date.isoDate).toSet();
  final entryCents = annotation.entryCents;
  if (entryCents != null &&
      entryCents != 0 &&
      !sourceMoneyCents.contains(entryCents)) {
    errors.add('entrada_nao_presente_na_origem');
  }
  if (annotation.paymentKind == LegacyPaymentKind.parcelado &&
      entryCents != null &&
      entryCents > 0 &&
      !_entryPattern.allMatches('${sale.description}\n${sale.notes}').any(
            (match) => _parseBrazilianMoney(match.group(1)!) == entryCents,
          )) {
    errors.add('entrada_nao_declarada_explicitamente');
  }
  final normalizedInstallments = <LegacyInstallmentProposal>[];
  final seenNumbers = <int>{};
  DateTime? previousDate;
  for (final installment in annotation.installments) {
    final date = _parseIsoCivilDate(installment.dueDate);
    if (installment.number <= 0 || !seenNumbers.add(installment.number)) {
      errors.add('numero_parcela_invalido_ou_duplicado');
    }
    if (installment.valueCents <= 0) {
      errors.add('valor_parcela_invalido');
    } else if (!sourceMoneyCents.contains(installment.valueCents)) {
      errors.add('valor_parcela_nao_presente_na_origem');
    }
    if (date == null) {
      errors.add('data_vencimento_invalida');
    } else if (!sourceDates.contains(installment.dueDate)) {
      errors.add('data_vencimento_nao_presente_na_origem');
    } else if (!_isPlausibleDueDate(sale, date)) {
      errors.add('data_vencimento_fora_da_janela_segura');
    } else if (previousDate != null && !date.isAfter(previousDate)) {
      errors.add('datas_nao_crescentes');
    }
    if (date != null) previousDate = date;
    if (installment.status != 'pago' && installment.status != 'pendente') {
      errors.add('status_parcela_invalido');
    }
    normalizedInstallments.add(installment);
  }
  for (var index = 0; index < normalizedInstallments.length; index++) {
    if (normalizedInstallments[index].number != index + 1) {
      errors.add('sequencia_parcelas_invalida');
      break;
    }
  }
  return _LlmValidation(
    errors: List.unmodifiable(errors.toSet()),
    installments: List.unmodifiable(normalizedInstallments),
  );
}

bool _isPlausibleDueDate(LegacySalesAuditSale sale, DateTime dueDate) {
  final saleDate = DateTime.parse(
    brasiliaIsoFromEpochMillis(sale.saleEpoch).substring(0, 10),
  );
  final difference = dueDate.difference(saleDate).inDays;
  return difference >= -366 && difference <= 730;
}

Set<int> _sourceMoneyCents(LegacySalesAuditSale sale) {
  final values = <int>{sale.totalCents, sale.receivedCents, sale.costCents};
  final source = '${sale.description}\n${sale.notes}';
  for (final match in _sourceNumberPattern.allMatches(source)) {
    final start = match.start;
    final end = match.end;
    final previous = start > 0 ? source[start - 1] : '';
    final next = end < source.length ? source[end] : '';
    if (previous == '/' || next == '/') continue;
    final parsed = _parseBrazilianMoney(match.group(0)!);
    if (parsed >= 0) values.add(parsed);
  }
  return values;
}

class _ScheduleValidation {
  const _ScheduleValidation(this.errors);

  final List<String> errors;
}

_ScheduleValidation _validateSchedule({
  required LegacyPaymentKind kind,
  required int totalCents,
  required int receivedCents,
  required int? entryCents,
  required List<LegacyInstallmentProposal> installments,
}) {
  if (kind != LegacyPaymentKind.parcelado || installments.isEmpty) {
    return const _ScheduleValidation([]);
  }
  final errors = <String>[];
  final entry = entryCents ?? 0;
  final installmentTotal = installments.fold<int>(
    0,
    (sum, installment) => sum + installment.valueCents,
  );
  final paidTotal = installments
      .where((installment) => installment.status == 'pago')
      .fold<int>(0, (sum, installment) => sum + installment.valueCents);
  final pendingTotal = installments
      .where((installment) => installment.status == 'pendente')
      .fold<int>(0, (sum, installment) => sum + installment.valueCents);
  if (entry < 0 || entry + installmentTotal != totalCents) {
    errors.add('entrada_mais_parcelas_nao_fecha_total');
  }
  if (entry + paidTotal != receivedCents) {
    errors.add('entrada_mais_parcelas_pagas_nao_fecha_recebido');
  }
  if (pendingTotal != totalCents - receivedCents) {
    errors.add('parcelas_pendentes_nao_fecham_saldo');
  }
  var foundPending = false;
  for (final installment in installments) {
    if (installment.status == 'pendente') foundPending = true;
    if (foundPending && installment.status == 'pago') {
      errors.add('parcela_paga_apos_parcela_pendente');
      break;
    }
  }
  return _ScheduleValidation(List.unmodifiable(errors));
}

class _PaymentRemoteCheck {
  const _PaymentRemoteCheck({
    required this.blockers,
    this.saleId,
    this.clientId,
    this.productId,
  });

  final List<String> blockers;
  final String? saleId;
  final String? clientId;
  final String? productId;
}

class _PaymentRemoteIndex {
  _PaymentRemoteIndex(LegacySalesRemoteSnapshot remote)
      : clientsByLegacyId =
            _groupByNullableInteger(remote.clients, 'legacy_id'),
        productsByIdentity = _groupProducts(remote.products),
        salesByLegacyId = _groupByNullableInteger(remote.sales, 'legacy_id'),
        itemsBySaleId = _groupByString(remote.items, 'venda_id'),
        installmentsBySaleId = _groupByString(remote.installments, 'venda_id');

  final Map<int, List<Map<String, dynamic>>> clientsByLegacyId;
  final Map<String, List<Map<String, dynamic>>> productsByIdentity;
  final Map<int, List<Map<String, dynamic>>> salesByLegacyId;
  final Map<String, List<Map<String, dynamic>>> itemsBySaleId;
  final Map<String, List<Map<String, dynamic>>> installmentsBySaleId;

  _PaymentRemoteCheck checkSale({
    required LegacySalesAuditSale source,
    required LegacyMigrationVenda? projection,
    required String empresaId,
  }) {
    final blockers = <String>[];
    if (projection == null) {
      return const _PaymentRemoteCheck(
        blockers: ['projecao_venda_ausente'],
      );
    }
    final sales = salesByLegacyId[source.legacyId] ?? const [];
    if (sales.length != 1) {
      blockers.add(
        sales.isEmpty ? 'venda_remota_ausente' : 'venda_remota_duplicada',
      );
      return _PaymentRemoteCheck(blockers: blockers);
    }
    final sale = sales.single;
    final saleId = _text(sale['id']);
    if (_text(sale['empresa_id']) != empresaId) {
      blockers.add('tenant_venda_divergente');
    }
    if (_remoteMoneyCents(sale['valor_total']) != source.totalCents) {
      blockers.add('valor_total_w_divergente');
    }
    if (_remoteMoneyCents(sale['valor_entrada']) != source.receivedCents) {
      blockers.add('valor_recebido_x_divergente');
    }

    final clients = clientsByLegacyId[projection.clienteLegacyId] ?? const [];
    String? clientId;
    if (clients.length != 1) {
      blockers.add(
        clients.isEmpty ? 'cliente_remoto_ausente' : 'cliente_remoto_duplicado',
      );
    } else {
      clientId = _text(clients.single['id']);
      if (_text(sale['cliente_id']) != clientId) {
        blockers.add('cliente_da_venda_nao_corresponde_A');
      }
    }

    final items = itemsBySaleId[saleId] ?? const [];
    String? productId;
    if (items.length != 1) {
      blockers
          .add(items.isEmpty ? 'item_remoto_ausente' : 'item_remoto_duplicado');
    } else {
      final item = items.single;
      productId = _text(item['produto_id']);
      if (_remoteInteger(item['quantidade']) != 1) {
        blockers.add('quantidade_item_divergente');
      }
      if (_remoteMoneyCents(item['preco_unitario']) != source.totalCents) {
        blockers.add('preco_item_w_divergente');
      }
      if (_remoteMoneyCents(item['custo_unitario']) != source.costCents) {
        blockers.add('custo_item_D_divergente');
      }
      final expectedName = source.description.trim().isEmpty
          ? 'Item legado sem descrição'
          : source.description.trim();
      final identity = legacyProductIdentity(expectedName);
      final products = productsByIdentity[identity] ?? const [];
      if (products.length != 1) {
        blockers.add(
          products.isEmpty
              ? 'produto_historico_ausente'
              : 'produto_historico_duplicado',
        );
      } else if (_text(products.single['id']) != productId) {
        blockers.add('item_ligado_ao_produto_historico_errado');
      }
    }

    final installments = installmentsBySaleId[saleId] ?? const [];
    final installmentNumbers = <int>{};
    var pendingCents = 0;
    var paidCents = 0;
    for (final installment in installments) {
      final number = _remoteInteger(installment['numero_parcela']);
      if (number <= 0 || !installmentNumbers.add(number)) {
        blockers.add('numero_parcela_duplicado_ou_invalido');
      }
      final value = _remoteMoneyCents(installment['valor']);
      if (_text(installment['status']) == 'pago') {
        paidCents += value;
      } else {
        pendingCents += value;
      }
    }
    if (pendingCents != source.balanceCents) {
      blockers.add('saldo_parcelas_diverge_w_menos_x');
    }
    if (_remoteMoneyCents(sale['valor_entrada']) + paidCents !=
        source.receivedCents) {
      blockers.add('recebido_remoto_diverge_x');
    }
    return _PaymentRemoteCheck(
      blockers: List.unmodifiable(blockers.toSet()),
      saleId: saleId,
      clientId: clientId,
      productId: productId,
    );
  }
}

class _CountAmountMatch {
  const _CountAmountMatch({
    required this.count,
    required this.amountCents,
    required this.quote,
  });

  final int count;
  final int amountCents;
  final String quote;

  @override
  bool operator ==(Object other) =>
      other is _CountAmountMatch &&
      other.count == count &&
      other.amountCents == amountCents &&
      other.quote == quote;

  @override
  int get hashCode => Object.hash(count, amountCents, quote);
}

class _EntryMatch {
  const _EntryMatch({required this.valueCents, required this.quote});

  final int valueCents;
  final String quote;
}

class _CivilDateMatch {
  const _CivilDateMatch({
    required this.value,
    required this.quote,
    required this.isoDate,
  });

  final DateTime value;
  final String quote;
  final String isoDate;
}

final _countAmountPattern = RegExp(
  r'(?<!\d)([2-9]|1\d|2[0-4])\s*[x×]\s*(?:r\$\s*)?'
  r'(\d{1,3}(?:\.\d{3})*(?:,\d{1,2})?|\d+(?:[.,]\d{1,2})?)',
  caseSensitive: false,
);
final _entryPattern = RegExp(
  r'\bentrada(?:\s+de)?\s*(?:r\$\s*)?'
  r'(\d{1,3}(?:\.\d{3})*(?:,\d{1,2})?|\d+(?:[.,]\d{1,2})?)',
  caseSensitive: false,
);
final _parcelWordPattern = RegExp(r'\bparcel\w*', caseSensitive: false);
final _creditHintPattern = RegExp(
  r'\b(?:fiado|pagamento|pagar|resta|restam|saldo|vencimento)\b',
  caseSensitive: false,
);
final _civilDatePattern = RegExp(
  r'(?<!\d)(0?[1-9]|[12]\d|3[01])\s*/\s*'
  r'(0?[1-9]|1[0-2])\s*/\s*((?:20)?\d{2})(?!\d)',
);
final _sourceNumberPattern = RegExp(
  r'(?<![\d/])\d{1,6}(?:[.,]\d{1,2})?(?![\d/])',
);

List<_CivilDateMatch> _extractCivilDates(String source) {
  final result = <_CivilDateMatch>[];
  for (final match in _civilDatePattern.allMatches(source)) {
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    var year = int.parse(match.group(3)!);
    if (year < 100) year += 2000;
    final value = DateTime.utc(year, month, day);
    if (value.year != year || value.month != month || value.day != day) {
      continue;
    }
    result.add(
      _CivilDateMatch(
        value: value,
        quote: match.group(0)!,
        isoDate: '${value.year.toString().padLeft(4, '0')}-'
            '${value.month.toString().padLeft(2, '0')}-'
            '${value.day.toString().padLeft(2, '0')}',
      ),
    );
  }
  return result;
}

int _parseBrazilianMoney(String value) {
  var normalized = value.trim().replaceAll(RegExp(r'\s+'), '');
  if (normalized.contains(',') && normalized.contains('.')) {
    normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
  } else if (normalized.contains(',')) {
    normalized = normalized.replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(?:\.\d{3})+$').hasMatch(normalized)) {
    normalized = normalized.replaceAll('.', '');
  }
  final parsed = num.tryParse(normalized);
  return parsed == null || !parsed.isFinite ? -1 : moneyToCents(parsed);
}

DateTime? _parseIsoCivilDate(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime.utc(year, month, day);
  return date.year == year && date.month == month && date.day == day
      ? date
      : null;
}

bool _strictlyIncreasing(List<DateTime> values) {
  for (var index = 1; index < values.length; index++) {
    if (!values[index].isAfter(values[index - 1])) return false;
  }
  return true;
}

Map<int, List<Map<String, dynamic>>> _groupByNullableInteger(
  List<Map<String, dynamic>> rows,
  String field,
) {
  final result = <int, List<Map<String, dynamic>>>{};
  for (final row in rows) {
    final value = _nullableRemoteInteger(row[field]);
    if (value == null) continue;
    result.putIfAbsent(value, () => []).add(row);
  }
  return result;
}

Map<String, List<Map<String, dynamic>>> _groupByString(
  List<Map<String, dynamic>> rows,
  String field,
) {
  final result = <String, List<Map<String, dynamic>>>{};
  for (final row in rows) {
    final value = _text(row[field]);
    if (value.isEmpty) continue;
    result.putIfAbsent(value, () => []).add(row);
  }
  return result;
}

Map<String, List<Map<String, dynamic>>> _groupProducts(
  List<Map<String, dynamic>> rows,
) {
  final result = <String, List<Map<String, dynamic>>>{};
  for (final row in rows) {
    if (_text(row['categoria']) != _legacyProductCategory ||
        _text(row['fornecedor']) != _legacyProductSupplier) {
      continue;
    }
    final identity = legacyProductIdentity(_text(row['nome']));
    result.putIfAbsent(identity, () => []).add(row);
  }
  return result;
}

int? _nullableRemoteInteger(Object? value) {
  if (value == null) return null;
  final parsed = value is num ? value : num.tryParse('$value');
  if (parsed == null || !parsed.isFinite || parsed != parsed.roundToDouble()) {
    return null;
  }
  return parsed.toInt();
}

int _remoteInteger(Object? value) => _nullableRemoteInteger(value) ?? -1;

int _remoteMoneyCents(Object? value) {
  final parsed = value is num ? value : num.tryParse('$value');
  return parsed == null || !parsed.isFinite ? -1 : moneyToCents(parsed);
}

String _text(Object? value) => value?.toString() ?? '';

Map<dynamic, dynamic> _requiredMap(Object? value, String field) {
  if (value is! Map) {
    throw LegacySalesAuditException('O campo $field deve ser um objeto.');
  }
  return value;
}

List<Map<String, dynamic>> _requiredMapList(Object? value, String field) {
  if (value is! List) {
    throw LegacySalesAuditException('O campo $field deve ser uma lista.');
  }
  return value
      .map(
        (item) => Map<String, dynamic>.from(_requiredMap(item, field)),
      )
      .toList(growable: false);
}

String _requiredText(Object? value, String field) {
  if (value is! String || value.isEmpty) {
    throw LegacySalesAuditException('O campo $field deve ser texto.');
  }
  return value;
}

int _requiredInteger(Object? value, String field) {
  final parsed = value is num ? value : num.tryParse('$value');
  if (parsed == null || !parsed.isFinite || parsed != parsed.roundToDouble()) {
    throw LegacySalesAuditException('O campo $field deve ser inteiro.');
  }
  return parsed.toInt();
}
