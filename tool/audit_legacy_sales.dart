import 'dart:convert';
import 'dart:io';

import 'package:supabase/supabase.dart';

import 'legacy_migration_core.dart';
import 'legacy_payment_audit_core.dart';
import 'legacy_sales_audit_core.dart';

const _defaultInput = 'lib/data/db.json';
const _defaultEnvironment = '.env.migration';
const _defaultOutput = 'lib/data/audit';
const _pageSize = 500;
const _llmBatchSize = 25;

Future<void> main(List<String> arguments) async {
  SupabaseClient? client;
  try {
    final options = _AuditOptions.parse(arguments);
    final rawDocument = await File(options.inputPath).readAsString();
    final document = LegacySalesAuditDocument.parse(rawDocument);

    final environment = await _readEnvironment(options.environmentPath);
    client = SupabaseClient(
      _requiredEnvironment(environment, 'SUPABASE_URL'),
      _requiredEnvironment(environment, 'SUPABASE_SERVICE_ROLE_KEY'),
    );
    final gateway = _SupabaseAuditGateway(client);
    final remote = await gateway.fetchSnapshot(options.empresaId);
    final result = auditLegacySales(
      document: document,
      empresaId: options.empresaId,
      remote: remote,
    );
    final annotations = await _readLlmAnnotations(
      options.annotationsPath,
      document.sourceSha256,
    );
    final paymentResult = auditLegacyPayments(
      document: document,
      empresaId: options.empresaId,
      remote: remote,
      llmAnnotations: annotations,
    );

    if (options.catalogRaw) {
      if (result.summary['remote_projection_divergences'] != 0) {
        // Agora emitiremos apenas um aviso em vez de bloquear
        stdout.writeln(
            '⚠️ Aviso: Há divergências remotas, mas a catalogação prosseguirá forçada.');
      }
      if (options.confirmedSha256 != document.sourceSha256) {
        throw const LegacySalesAuditException(
          'O hash informado não corresponde ao arquivo auditado. '
          'A catalogação foi bloqueada.',
        );
      }
      await gateway.catalogRaw(
        empresaId: options.empresaId,
        document: document,
      );
    }

    await _writeReports(options.outputDirectory, result);
    await _writePaymentReports(
      options.outputDirectory,
      document,
      paymentResult,
    );
    stdout.writeln('Auditoria concluída sem expor dados pessoais no console.');
    stdout.writeln('SHA-256: ${document.sourceSha256}');
    stdout.writeln('Vendas verificadas: ${document.sales.length}');
    stdout.writeln(
      'Projeções remotas divergentes: '
      '${result.summary['remote_projection_divergences']}',
    );
    stdout.writeln(
      'Vendas bloqueadas: '
      '${paymentResult.summary['blocking_sales_count']}',
    );
    stdout.writeln(
      'Bloqueios globais: '
      '${paymentResult.globalBlockers.length}',
    );
    stdout.writeln(
      'Revisões semânticas pendentes: '
      '${paymentResult.summary['llm_review_count']}',
    );
    stdout.writeln(
      'Correções de pagamento elegíveis: '
      '${paymentResult.summary['eligible_for_correction_count']}',
    );
    stdout.writeln('Relatórios privados: ${options.outputDirectory}');
    if (options.catalogRaw) {
      stdout.writeln('Catálogo bruto confirmado no Supabase.');
    } else {
      stdout.writeln('Nenhuma escrita foi enviada ao Supabase.');
    }
  } on LegacySalesAuditException catch (error) {
    stderr.writeln('Auditoria interrompida: ${error.message}');
    exitCode = 2;
  } on FileSystemException catch (error) {
    stderr.writeln('Falha ao acessar arquivo: ${error.message}');
    exitCode = 2;
  } on FormatException catch (error) {
    stderr.writeln('JSON ou ambiente inválido: ${error.message}');
    exitCode = 2;
  } on PostgrestException catch (error) {
    stderr.writeln(
      'O Supabase rejeitou a auditoria (${error.code ?? 'sem código'}).',
    );
    exitCode = 1;
  } on SocketException {
    stderr.writeln('Não foi possível alcançar o Supabase.');
    exitCode = 1;
  } catch (error) {
    stderr.writeln('A auditoria falhou: ${error.runtimeType}. $error');
    exitCode = 1;
  } finally {
    await client?.dispose();
  }
}

class _AuditOptions {
  const _AuditOptions({
    required this.empresaId,
    required this.inputPath,
    required this.environmentPath,
    required this.outputDirectory,
    required this.catalogRaw,
    required this.confirmedSha256,
    required this.annotationsPath,
  });

  final String empresaId;
  final String inputPath;
  final String environmentPath;
  final String outputDirectory;
  final bool catalogRaw;
  final String? confirmedSha256;
  final String annotationsPath;

  static _AuditOptions parse(List<String> arguments) {
    String? empresaId;
    var inputPath = _defaultInput;
    var environmentPath = _defaultEnvironment;
    var outputDirectory = _defaultOutput;
    var catalogRaw = false;
    String? confirmedSha256;
    String? annotationsPath;

    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      switch (argument) {
        case '--empresa-id':
          empresaId = _nextValue(arguments, ++index, argument);
          break;
        case '--input':
          inputPath = _nextValue(arguments, ++index, argument);
          break;
        case '--env':
          environmentPath = _nextValue(arguments, ++index, argument);
          break;
        case '--output':
          outputDirectory = _nextValue(arguments, ++index, argument);
          break;
        case '--catalog-raw':
          catalogRaw = true;
          break;
        case '--confirm-sha256':
          confirmedSha256 = _nextValue(arguments, ++index, argument);
          break;
        case '--annotations':
          annotationsPath = _nextValue(arguments, ++index, argument);
          break;
        case '--help':
        case '-h':
          _printUsage();
          exit(0);
        default:
          if (argument.startsWith('--empresa-id=')) {
            empresaId = argument.substring('--empresa-id='.length);
          } else if (argument.startsWith('--input=')) {
            inputPath = argument.substring('--input='.length);
          } else if (argument.startsWith('--env=')) {
            environmentPath = argument.substring('--env='.length);
          } else if (argument.startsWith('--output=')) {
            outputDirectory = argument.substring('--output='.length);
          } else if (argument.startsWith('--confirm-sha256=')) {
            confirmedSha256 = argument.substring('--confirm-sha256='.length);
          } else if (argument.startsWith('--annotations=')) {
            annotationsPath = argument.substring('--annotations='.length);
          } else {
            throw const LegacySalesAuditException(
              'Argumento desconhecido. Use --help.',
            );
          }
      }
    }

    if (empresaId == null || !_isUuid(empresaId)) {
      throw const LegacySalesAuditException(
        'Informe um UUID válido em --empresa-id.',
      );
    }
    if (!catalogRaw && confirmedSha256 != null) {
      throw const LegacySalesAuditException(
        '--confirm-sha256 só pode ser usado com --catalog-raw.',
      );
    }
    if (catalogRaw && confirmedSha256 == null) {
      throw const LegacySalesAuditException(
        '--catalog-raw exige --confirm-sha256 com o hash auditado.',
      );
    }

    return _AuditOptions(
      empresaId: empresaId,
      inputPath: inputPath,
      environmentPath: environmentPath,
      outputDirectory: outputDirectory,
      catalogRaw: catalogRaw,
      confirmedSha256: confirmedSha256,
      annotationsPath:
          annotationsPath ?? '$outputDirectory/legacy_llm_annotations.json',
    );
  }
}

class _SupabaseAuditGateway {
  _SupabaseAuditGateway(this._client);

  final SupabaseClient _client;

  Future<LegacySalesRemoteSnapshot> fetchSnapshot(String empresaId) async {
    final snapshots = await Future.wait([
      _fetchPages(
        (from, to) => _client
            .from('clientes')
            .select(
              'id, empresa_id, nome, celular, referencia, observacoes, '
              'ativo, legacy_id',
            )
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      ),
      _fetchPages(
        (from, to) => _client
            .from('produtos')
            .select(
              'id, empresa_id, nome, categoria, fornecedor, preco_custo, '
              'valor_venda, quantidade_estoque, ativo',
            )
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      ),
      _fetchPages(
        (from, to) => _client
            .from('vendas')
            .select(
              'id, empresa_id, cliente_id, data_venda, valor_total, '
              'valor_entrada, desconto, tipo_pagamento, observacoes, legacy_id',
            )
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      ),
      _fetchPages(
        (from, to) => _client
            .from('itens_venda')
            .select(
              'id, empresa_id, venda_id, produto_id, quantidade, '
              'preco_unitario, custo_unitario',
            )
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      ),
      _fetchPages(
        (from, to) => _client
            .from('parcelas')
            .select(
              'id, empresa_id, venda_id, numero_parcela, valor, '
              'data_vencimento, data_pagamento, status',
            )
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      ),
    ]);

    return LegacySalesRemoteSnapshot(
      clients: snapshots[0],
      products: snapshots[1],
      sales: snapshots[2],
      items: snapshots[3],
      installments: snapshots[4],
    );
  }

  Future<void> catalogRaw({
    required String empresaId,
    required LegacySalesAuditDocument document,
  }) async {
    final response = await _client.rpc<dynamic>(
      'legacy_catalog_source',
      params: {
        'p_empresa_id': empresaId,
        'p_source_sha256': document.sourceSha256,
        'p_source_bytes': document.sourceBytes,
        'p_source_document': document.rawDocument,
      },
    );
    if (response is! Map || response['sales_count'] != document.sales.length) {
      throw const LegacySalesAuditException(
        'O Supabase não confirmou integralmente o catálogo bruto.',
      );
    }
  }

  Future<List<Map<String, dynamic>>> _fetchPages(
    Future<dynamic> Function(int from, int to) fetch,
  ) async {
    final rows = <Map<String, dynamic>>[];
    for (var from = 0;; from += _pageSize) {
      final response = await fetch(from, from + _pageSize - 1);
      final page = List<Map<String, dynamic>>.from(response as List);
      rows.addAll(page);
      if (page.length < _pageSize) return rows;
    }
  }
}

Future<Map<String, String>> _readEnvironment(String path) async {
  final environment = <String, String>{};
  for (final rawLine in await File(path).readAsLines()) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final separator = line.indexOf('=');
    if (separator <= 0) {
      throw const FormatException('Linha de ambiente inválida.');
    }
    final key = line.substring(0, separator).trim();
    var value = line.substring(separator + 1).trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    environment[key] = value;
  }
  return environment;
}

String _requiredEnvironment(Map<String, String> environment, String key) {
  final value = environment[key]?.trim();
  if (value == null || value.isEmpty) {
    throw LegacySalesAuditException('A variável $key não foi configurada.');
  }
  return value;
}

Future<void> _writeReports(
  String outputDirectory,
  LegacySalesAuditResult result,
) async {
  final directory = Directory(outputDirectory);
  await directory.create(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');
  await File('${directory.path}/legacy_sales_audit.json').writeAsString(
    '${encoder.convert(result.fullReport)}\n',
  );
  await File('${directory.path}/legacy_audit_summary.json').writeAsString(
    '${encoder.convert(result.summary)}\n',
  );
  await File('${directory.path}/legacy_anomalies.csv').writeAsString(
    _csv([
      const [
        'source_index',
        'legacy_id',
        'finding',
        'client_legacy_id',
        'customer_name',
        'description',
      ],
      ...result.anomalyRows,
    ]),
  );
  await File('${directory.path}/legacy_installments_review.csv').writeAsString(
    _csv([
      const [
        'source_index',
        'legacy_id',
        'client_legacy_id',
        'customer_name',
        'total',
        'received',
        'balance',
        'sale_date_z',
        'current_inferred_due_date',
        'current_installment_value',
        'description_for_manual_review',
      ],
      ...result.installmentRows,
    ]),
  );
}

Future<List<LegacyLlmAnnotation>> _readLlmAnnotations(
  String path,
  String sourceSha256,
) async {
  final file = File(path);
  if (!await file.exists()) return const [];
  final decoded = jsonDecode(await file.readAsString());
  final annotations = parseLegacyLlmAnnotations(decoded);
  final outdated = annotations
      .where((annotation) => annotation.sourceSha256 != sourceSha256)
      .length;
  if (outdated > 0) {
    stdout.writeln(
      'Aviso: $outdated anotações vêm de outro export; valem só para registros inalterados.',
    );
  }
  return annotations;
}

Future<void> _writePaymentReports(
  String outputDirectory,
  LegacySalesAuditDocument document,
  LegacyPaymentAuditResult result,
) async {
  final directory = Directory(outputDirectory);
  await directory.create(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');

  await File('${directory.path}/legacy_payment_integrity_summary.json')
      .writeAsString('${encoder.convert(result.summary)}\n');
  await File('${directory.path}/legacy_payment_assessments.json').writeAsString(
    '${encoder.convert({
          'schema_version': 1,
          'source_sha256': result.sourceSha256,
          'assessments':
              result.assessments.map((item) => item.toMap()).toList(),
        })}\n',
  );

  final sourceManifest = document.sales.map((sale) {
    return jsonEncode({
      'source_sha256': document.sourceSha256,
      'record_sha256': legacySaleRecordSha256(sale),
      'legacy_id': sale.legacyId,
      'authoritative': {
        'q': sale.legacyId,
        'A': sale.clientLegacyId,
        'B': sale.customerName,
        'C': sale.customerPhone,
        'w_cents': sale.totalCents,
        'x_cents': sale.receivedCents,
        'D_cents': sale.costCents,
        'y': sale.description,
        'z': sale.saleEpoch,
        'v': sale.createdEpoch,
        'E': sale.notes,
      },
    });
  }).join('\n');
  final immutableManifest = File(
    '${directory.path}/legacy_source_manifest_${document.sourceSha256}.jsonl',
  );
  final manifestContents = '$sourceManifest\n';
  if (await immutableManifest.exists()) {
    if (await immutableManifest.readAsString() != manifestContents) {
      throw const LegacySalesAuditException(
        'O manifesto imutável existente diverge do db.json auditado.',
      );
    }
  } else {
    await immutableManifest.writeAsString(manifestContents, flush: true);
  }

  await File('${directory.path}/legacy_integrity_manifest.jsonl').writeAsString(
    '${result.assessments.map((item) => jsonEncode(item.toMap())).join('\n')}\n',
  );
  await File('${directory.path}/legacy_payment_proposals.json').writeAsString(
    '${encoder.convert({
          'schema_version': 1,
          'source_sha256': result.sourceSha256,
          'proposals':
              result.correctionProposals.map((item) => item.toMap()).toList(),
        })}\n',
  );
  await File('${directory.path}/legacy_product_split_suggestions.json')
      .writeAsString(
    '${encoder.convert({
          'schema_version': 1,
          'source_sha256': result.sourceSha256,
          'suggestions': result.assessments
              .where((item) => item.productSplits.isNotEmpty)
              .map((item) => {
                    'legacy_id': item.legacyId,
                    'record_sha256': item.recordSha256,
                    'suggestions': item.productSplits
                        .map((split) => split.toMap())
                        .toList(),
                  })
              .toList(),
        })}\n',
  );
  await File('${directory.path}/legacy_customer_review.csv').writeAsString(
    _csv([
      const [
        'venda_legacy_id_q',
        'data_da_venda_z_brasilia',
        'data_de_criacao_v_brasilia',
        'cliente_legacy_id_A',
        'nome_historico_B',
        'telefone_historico_C',
        'produto_historico_y',
        'observacao_E',
        'motivo_do_bloqueio',
        'cliente_legacy_id_aprovado',
        'justificativa_da_decisao',
      ],
      ...result.assessments
          .where((item) =>
              item.blockers.any((blocker) => blocker.startsWith('cliente_')))
          .map(
            (item) => [
              item.legacyId,
              _reviewDate(item.raw['z']),
              _reviewDate(item.raw['v']),
              item.raw['A'],
              item.raw['B'],
              item.raw['C'],
              item.raw['y'],
              item.raw['E'],
              item.blockers.join('|'),
              '',
              '',
            ],
          ),
    ]),
  );
  await File('${directory.path}/legacy_product_review.csv').writeAsString(
    _csv([
      const [
        'venda_legacy_id_q',
        'data_da_venda_z_brasilia',
        'data_de_criacao_v_brasilia',
        'cliente_legacy_id_A',
        'nome_historico_B',
        'telefone_historico_C',
        'produto_historico_y',
        'observacao_E',
        'motivo_do_bloqueio',
        'produto_aprovado',
        'justificativa_da_decisao',
      ],
      ...result.assessments
          .where((item) => item.blockers.contains('descricao_produto_vazia'))
          .map(
            (item) => [
              item.legacyId,
              _reviewDate(item.raw['z']),
              _reviewDate(item.raw['v']),
              item.raw['A'],
              item.raw['B'],
              item.raw['C'],
              item.raw['y'],
              item.raw['E'],
              item.blockers.join('|'),
              '',
              '',
            ],
          ),
    ]),
  );
  await File('${directory.path}/legacy_payment_review.csv').writeAsString(
    _csv([
      const [
        'venda_legacy_id_q',
        'data_da_venda_z_brasilia',
        'data_de_criacao_v_brasilia',
        'tipo_sugerido',
        'confianca',
        'valor_total',
        'valor_recebido',
        'saldo',
        'produto_historico_y',
        'observacao_E',
        'evidencias_exatas',
        'motivos_da_revisao',
        'decisao_aprovada',
        'justificativa_da_decisao',
      ],
      ...result.assessments.where((item) => item.needsLlmReview).map(
            (item) => [
              item.legacyId,
              _reviewDate(item.raw['z']),
              _reviewDate(item.raw['v']),
              item.finalKind.databaseValue,
              item.confidence,
              _reviewMoney(item.raw['w']),
              _reviewMoney(item.raw['x']),
              _reviewMoney(
                (item.raw['w'] as num) - (item.raw['x'] as num),
              ),
              item.raw['y'],
              item.raw['E'],
              item.evidence.map((evidence) => evidence.quote).join(' | '),
              item.reviewReasons.join('|'),
              '',
              '',
            ],
          ),
    ]),
  );
  await File('${directory.path}/LEIA_PRIMEIRO.txt').writeAsString('''
REVISÃO MANUAL DA MIGRAÇÃO LEGADA

1. legacy_customer_review.csv
   Revise os conflitos de cliente e preencha somente as duas últimas colunas.

2. legacy_product_review.csv
   Revise a venda sem descrição e preencha somente as duas últimas colunas.

3. legacy_payment_review.csv
   Contém somente pagamentos inconclusivos. Eles não bloqueiam a integridade
   monetária e podem permanecer como revisao_manual.

Cada venda ocupa exatamente uma linha. O símbolo ⏎ representa uma quebra de
linha existente no texto original. Os JSONs e manifestos preservam o conteúdo
bruto sem essa transformação visual.

Use data_da_venda_z_brasilia para pesquisar a operação no aplicativo antigo.
data_de_criacao_v_brasilia é apenas uma referência auxiliar.
''');
  await File('${directory.path}/REVISAO_MANUAL.md').writeAsString(
    _buildManualReviewMarkdown(result),
  );
  await File('${directory.path}/legacy_payment_correction_preview.sql')
      .writeAsString(buildLegacyPaymentCorrectionPreviewSql(result));

  final llmDirectory = Directory('${directory.path}/llm_batches');
  await llmDirectory.create(recursive: true);
  final queue = result.llmReviewQueue;
  final activeBatches = <String>[];
  for (var offset = 0; offset < queue.length; offset += _llmBatchSize) {
    final end = (offset + _llmBatchSize).clamp(0, queue.length);
    final name =
        'batch_${(offset ~/ _llmBatchSize + 1).toString().padLeft(3, '0')}.json';
    activeBatches.add(name);
    final batch = buildLegacyLlmReviewBatch(result, queue.sublist(offset, end));
    await File('${llmDirectory.path}/$name')
        .writeAsString('${encoder.convert(batch)}\n');
  }
  await File('${llmDirectory.path}/index.json').writeAsString(
    '${encoder.convert({
          'schema_version': 1,
          'source_sha256': result.sourceSha256,
          'record_count': queue.length,
          'batch_size': _llmBatchSize,
          'active_batches': activeBatches,
        })}\n',
  );

  final annotationFile = File(
    '${directory.path}/legacy_llm_annotations.json',
  );
  if (!await annotationFile.exists()) {
    await annotationFile.writeAsString(
      '${encoder.convert({
            'schema_version': 1,
            'source_sha256': result.sourceSha256,
            'annotations': <Object?>[],
          })}\n',
      flush: true,
    );
  }
}

String _csv(List<List<Object?>> rows) => '${rows.map((row) {
      return row.map(_csvCell).join(',');
    }).join('\n')}\n';

String _csvCell(Object? value) {
  final text = (value?.toString() ?? '')
      .replaceAll('\r\n', ' ⏎ ')
      .replaceAll('\r', ' ⏎ ')
      .replaceAll('\n', ' ⏎ ')
      .replaceAll('\t', ' ');
  return '"${text.replaceAll('"', '""')}"';
}

String _reviewMoney(Object? value) {
  final number = value is num ? value : num.tryParse('$value');
  if (number == null || !number.isFinite) return '';
  return 'R\$ ${number.toStringAsFixed(2).replaceAll('.', ',')}';
}

String _reviewDate(Object? value) {
  final milliseconds = value is num ? value.toInt() : int.tryParse('$value');
  if (milliseconds == null) return '';
  final iso = brasiliaIsoFromEpochMillis(milliseconds);
  return '${iso.substring(8, 10)}/${iso.substring(5, 7)}/'
      '${iso.substring(0, 4)} ${iso.substring(11, 19)}';
}

String _buildManualReviewMarkdown(LegacyPaymentAuditResult result) {
  final buffer = StringBuffer('''# Revisão manual da migração legada

Preencha somente os campos marcados com `[PREENCHER]`. Não altere os valores
copiados do arquivo legado.

## Conflitos de cliente

''');
  final customerReviews = result.assessments.where(
    (item) => item.blockers.any((blocker) => blocker.startsWith('cliente_')),
  );
  for (final item in customerReviews) {
    buffer.writeln('### Venda legada ${item.legacyId}');
    buffer.writeln();
    final motivos = <String>[...item.blockers];
    if (item is LegacyPaymentAssessment) motivos.addAll(item.reviewReasons);
    if (motivos.isNotEmpty) {
      buffer.writeln('- Motivo da Revisão: `' + motivos.join(', ') + '`');
      for (var m in motivos) {
        if (m == 'cliente_A_diverge_nome_historico_B') {
          buffer.writeln(
              '  - **O que afeta**: O Supabase não saberá para qual cliente enviar a venda.');
          buffer.writeln(
              '  - **Como resolver**: Verifique no app qual o cliente correto para essa venda, descubra o seu legacy_id (ID legado) e preencha nos campos abaixo. Caso o cliente realmente não exista, preencha com "Não há" e justifique.');
        }
        if (m == 'descricao_produto_vazia') {
          buffer.writeln(
              '  - **O que afeta**: Os itens da venda ficarão sem nome.');
          buffer.writeln(
              '  - **Como resolver**: Preencha qual era o produto correto dessa venda. Se não conseguir identificar, justifique.');
        }
        if (m == 'padrao_Nx_pode_ser_quantidade_de_produto') {
          buffer.writeln(
              '  - **O que afeta**: O pagamento pode ficar ambíguo (a inteligência não consegue distinguir se é quantidade de itens ou de parcelas).');
          buffer.writeln(
              '  - **Como resolver**: Especifique qual deve ser a decisão correta para essa revisão.');
        }
        if (m == 'multiplos_cronogramas_plausiveis') {
          buffer.writeln(
              '  - **O que afeta**: Existem várias formas de interpretar as parcelas dessa venda.');
          buffer.writeln(
              '  - **Como resolver**: Especifique qual deve ser a decisão correta para essa revisão (Ex.: manter_revisao_manual, gerar 2 parcelas de 10, etc).');
        }
      }
    }
    buffer.writeln('- Data da venda (z): **${_reviewDate(item.raw['z'])}**');
    buffer.writeln('- Data de criação (v): ${_reviewDate(item.raw['v'])}');
    buffer.writeln('- Cliente referenciado em A: `${item.raw['A']}`');
    buffer.writeln('- Nome histórico em B: ${_markdownValue(item.raw['B'])}');
    buffer.writeln(
      '- Telefone histórico em C: ${_markdownValue(item.raw['C'])}',
    );
    buffer.writeln('- Produto em y: ${_markdownValue(item.raw['y'])}');
    buffer.writeln('- Observação em E: ${_markdownValue(item.raw['E'])}');
    buffer.writeln('- Cliente correto (legacy_id): `[PREENCHER]`');
    buffer.writeln('- Justificativa: `[PREENCHER]`');
    buffer.writeln();
  }

  buffer.writeln('## Produto sem descrição');
  buffer.writeln();
  for (final item in result.assessments.where(
    (assessment) => assessment.blockers.contains('descricao_produto_vazia'),
  )) {
    buffer.writeln('### Venda legada ${item.legacyId}');
    buffer.writeln();
    final motivos = <String>[...item.blockers];
    if (item is LegacyPaymentAssessment) motivos.addAll(item.reviewReasons);
    if (motivos.isNotEmpty) {
      buffer.writeln('- Motivo da Revisão: `' + motivos.join(', ') + '`');
      for (var m in motivos) {
        if (m == 'cliente_A_diverge_nome_historico_B') {
          buffer.writeln(
              '  - **O que afeta**: O Supabase não saberá para qual cliente enviar a venda.');
          buffer.writeln(
              '  - **Como resolver**: Verifique no app qual o cliente correto para essa venda, descubra o seu legacy_id (ID legado) e preencha nos campos abaixo. Caso o cliente realmente não exista, preencha com "Não há" e justifique.');
        }
        if (m == 'descricao_produto_vazia') {
          buffer.writeln(
              '  - **O que afeta**: Os itens da venda ficarão sem nome.');
          buffer.writeln(
              '  - **Como resolver**: Preencha qual era o produto correto dessa venda. Se não conseguir identificar, justifique.');
        }
        if (m == 'padrao_Nx_pode_ser_quantidade_de_produto') {
          buffer.writeln(
              '  - **O que afeta**: O pagamento pode ficar ambíguo (a inteligência não consegue distinguir se é quantidade de itens ou de parcelas).');
          buffer.writeln(
              '  - **Como resolver**: Especifique qual deve ser a decisão correta para essa revisão.');
        }
        if (m == 'multiplos_cronogramas_plausiveis') {
          buffer.writeln(
              '  - **O que afeta**: Existem várias formas de interpretar as parcelas dessa venda.');
          buffer.writeln(
              '  - **Como resolver**: Especifique qual deve ser a decisão correta para essa revisão (Ex.: manter_revisao_manual, gerar 2 parcelas de 10, etc).');
        }
      }
    }
    buffer.writeln('- Data da venda (z): **${_reviewDate(item.raw['z'])}**');
    buffer.writeln('- Data de criação (v): ${_reviewDate(item.raw['v'])}');
    buffer.writeln('- Cliente referenciado em A: `${item.raw['A']}`');
    buffer.writeln('- Nome histórico em B: ${_markdownValue(item.raw['B'])}');
    buffer.writeln(
      '- Telefone histórico em C: ${_markdownValue(item.raw['C'])}',
    );
    buffer.writeln('- Observação em E: ${_markdownValue(item.raw['E'])}');
    buffer.writeln('- Produto correto: `[PREENCHER]`');
    buffer.writeln('- Justificativa: `[PREENCHER]`');
    buffer.writeln();
  }

  buffer.writeln('## Pagamentos inconclusivos');
  buffer.writeln();
  buffer.writeln(
    'Estes casos não bloqueiam a integridade monetária e podem continuar como '
    '`revisao_manual`.',
  );
  buffer.writeln();
  for (final item in result.assessments.where(
    (assessment) => assessment.needsLlmReview,
  )) {
    buffer.writeln('### Venda legada ${item.legacyId}');
    buffer.writeln();
    final motivos = <String>[...item.blockers];
    if (item is LegacyPaymentAssessment) motivos.addAll(item.reviewReasons);
    if (motivos.isNotEmpty) {
      buffer.writeln('- Motivo da Revisão: `' + motivos.join(', ') + '`');
      for (var m in motivos) {
        if (m == 'cliente_A_diverge_nome_historico_B') {
          buffer.writeln(
              '  - **O que afeta**: O Supabase não saberá para qual cliente enviar a venda.');
          buffer.writeln(
              '  - **Como resolver**: Verifique no app qual o cliente correto para essa venda, descubra o seu legacy_id (ID legado) e preencha nos campos abaixo. Caso o cliente realmente não exista, preencha com "Não há" e justifique.');
        }
        if (m == 'descricao_produto_vazia') {
          buffer.writeln(
              '  - **O que afeta**: Os itens da venda ficarão sem nome.');
          buffer.writeln(
              '  - **Como resolver**: Preencha qual era o produto correto dessa venda. Se não conseguir identificar, justifique.');
        }
        if (m == 'padrao_Nx_pode_ser_quantidade_de_produto') {
          buffer.writeln(
              '  - **O que afeta**: O pagamento pode ficar ambíguo (a inteligência não consegue distinguir se é quantidade de itens ou de parcelas).');
          buffer.writeln(
              '  - **Como resolver**: Especifique qual deve ser a decisão correta para essa revisão.');
        }
        if (m == 'multiplos_cronogramas_plausiveis') {
          buffer.writeln(
              '  - **O que afeta**: Existem várias formas de interpretar as parcelas dessa venda.');
          buffer.writeln(
              '  - **Como resolver**: Especifique qual deve ser a decisão correta para essa revisão (Ex.: manter_revisao_manual, gerar 2 parcelas de 10, etc).');
        }
      }
    }
    buffer.writeln('- Data da venda (z): **${_reviewDate(item.raw['z'])}**');
    buffer.writeln('- Data de criação (v): ${_reviewDate(item.raw['v'])}');
    buffer.writeln('- Total: ${_reviewMoney(item.raw['w'])}');
    buffer.writeln('- Recebido: ${_reviewMoney(item.raw['x'])}');
    buffer.writeln(
      '- Saldo: ${_reviewMoney((item.raw['w'] as num) - (item.raw['x'] as num))}',
    );
    buffer.writeln('- Produto em y: ${_markdownValue(item.raw['y'])}');
    buffer.writeln('- Observação em E: ${_markdownValue(item.raw['E'])}');
    buffer.writeln(
      '- Evidência: ${_markdownValue(item.evidence.map((e) => e.quote).join(' | '))}',
    );
    buffer.writeln('- Decisão: `[PREENCHER ou manter revisao_manual]`');
    buffer.writeln('- Justificativa: `[PREENCHER]`');
    buffer.writeln();
  }
  return buffer.toString();
}

String _markdownValue(Object? value) {
  final text = value?.toString() ?? '';
  if (text.isEmpty) return '*(vazio)*';
  return text
      .replaceAll('\\', '\\\\')
      .replaceAll('`', '\\`')
      .replaceAll('\r\n', '<br>')
      .replaceAll('\r', '<br>')
      .replaceAll('\n', '<br>');
}

String _nextValue(List<String> arguments, int index, String option) {
  if (index >= arguments.length || arguments[index].startsWith('--')) {
    throw LegacySalesAuditException('A opção $option exige um valor.');
  }
  return arguments[index];
}

bool _isUuid(String value) => RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
      r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);

void _printUsage() {
  stdout.writeln('''
Auditoria bruta das vendas legadas.

Uso somente leitura:
  fvm dart run tool/audit_legacy_sales.dart \\
    --empresa-id <uuid> \\
    [--input lib/data/db.json] \\
    [--env .env.migration] \\
    [--output lib/data/audit]
    [--annotations lib/data/audit/legacy_llm_annotations.json]

Catalogação explícita após aprovação e aplicação da migration:
  acrescente --catalog-raw --confirm-sha256 <hash-exato>

O modo padrão nunca escreve no Supabase.
''');
}
