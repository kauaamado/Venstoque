import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'legacy_migration_core.dart';

const legacySaleKeys = <String>{
  'u',
  'v',
  'w',
  'x',
  'y',
  'z',
  'A',
  'B',
  'C',
  'D',
  'E',
  'q',
};

const legacyClientKeys = <String>{
  'a',
  'b',
  'c',
  'd',
  'e',
  'f',
  'g',
  'h',
};

class LegacySalesAuditException implements Exception {
  const LegacySalesAuditException(this.message);

  final String message;

  @override
  String toString() => 'LegacySalesAuditException: $message';
}

class LegacySalesAuditDocument {
  LegacySalesAuditDocument._({
    required this.rawDocument,
    required this.source,
    required this.sourceSha256,
    required this.sourceBytes,
    required this.sales,
    required this.clientNamesById,
  });

  factory LegacySalesAuditDocument.parse(String rawDocument) {
    final decoded = jsonDecode(rawDocument);
    if (decoded is! Map) {
      throw const LegacySalesAuditException(
        'A raiz do arquivo legado deve ser um objeto JSON.',
      );
    }

    final source = Map<String, dynamic>.from(decoded);
    const expectedRootKeys = {'sales', 'clients', 'products'};
    final rootKeys = source.keys.toSet();
    if (rootKeys.length != expectedRootKeys.length ||
        !rootKeys.containsAll(expectedRootKeys)) {
      throw const LegacySalesAuditException(
        'O arquivo legado deve conter sales, clients e products.',
      );
    }

    final rawSales = source['sales'];
    final rawClients = source['clients'];
    final rawProducts = source['products'];
    if (rawSales is! List || rawClients is! List || rawProducts is! List) {
      throw const LegacySalesAuditException(
        'As propriedades sales, clients e products devem ser listas.',
      );
    }

    final clientNamesById = <int, String>{};
    for (var index = 0; index < rawClients.length; index++) {
      final raw = rawClients[index];
      if (raw is! Map) {
        throw LegacySalesAuditException(
          'Cliente inválido na posição ${index + 1}.',
        );
      }
      final client = Map<String, dynamic>.from(raw);
      _requireExactKeys(client, legacyClientKeys, 'cliente', index + 1);
      final id = _requireInteger(client['a'], 'clients[$index].a');
      final name = _requireString(client['c'], 'clients[$index].c');
      if (clientNamesById.containsKey(id)) {
        throw LegacySalesAuditException(
          'O cliente legado $id aparece mais de uma vez.',
        );
      }
      clientNamesById[id] = name;
    }

    final saleIds = <int>{};
    final sales = <LegacySalesAuditSale>[];
    for (var index = 0; index < rawSales.length; index++) {
      final raw = rawSales[index];
      if (raw is! Map) {
        throw LegacySalesAuditException(
          'Venda inválida na posição ${index + 1}.',
        );
      }
      final sale = LegacySalesAuditSale.fromRaw(
        index: index,
        raw: Map<String, dynamic>.from(raw),
        clientNamesById: clientNamesById,
      );
      if (!saleIds.add(sale.legacyId)) {
        throw LegacySalesAuditException(
          'A venda legada ${sale.legacyId} aparece mais de uma vez.',
        );
      }
      sales.add(sale);
    }

    final bytes = utf8.encode(rawDocument);
    return LegacySalesAuditDocument._(
      rawDocument: rawDocument,
      source: Map.unmodifiable(source),
      sourceSha256: sha256.convert(bytes).toString(),
      sourceBytes: bytes.length,
      sales: List.unmodifiable(sales),
      clientNamesById: Map.unmodifiable(clientNamesById),
    );
  }

  final String rawDocument;
  final Map<String, dynamic> source;
  final String sourceSha256;
  final int sourceBytes;
  final List<LegacySalesAuditSale> sales;
  final Map<int, String> clientNamesById;
}

class LegacySalesAuditSale {
  LegacySalesAuditSale._({
    required this.sourceIndex,
    required this.raw,
    required this.legacyId,
    required this.clientLegacyId,
    required this.year,
    required this.createdEpoch,
    required this.saleEpoch,
    required this.totalCents,
    required this.receivedCents,
    required this.costCents,
    required this.description,
    required this.customerName,
    required this.customerPhone,
    required this.notes,
    required this.findings,
  });

  factory LegacySalesAuditSale.fromRaw({
    required int index,
    required Map<String, dynamic> raw,
    required Map<int, String> clientNamesById,
  }) {
    _requireExactKeys(raw, legacySaleKeys, 'venda', index + 1);

    final legacyId = _requireInteger(raw['q'], 'sales[$index].q');
    final clientLegacyId = _requireInteger(raw['A'], 'sales[$index].A');
    final year = _requireInteger(raw['u'], 'sales[$index].u');
    final createdEpoch = _requireEpoch(raw['v'], 'sales[$index].v');
    final saleEpoch = _requireEpoch(raw['z'], 'sales[$index].z');
    final totalCents = _requireMoney(raw['w'], 'sales[$index].w');
    final receivedCents = _requireMoney(raw['x'], 'sales[$index].x');
    final costCents = _requireMoney(raw['D'], 'sales[$index].D');
    final description = _requireString(raw['y'], 'sales[$index].y');
    final customerName = _requireString(raw['B'], 'sales[$index].B');
    final customerPhone = _requireString(raw['C'], 'sales[$index].C');
    final notes = _requireString(raw['E'], 'sales[$index].E');

    if (totalCents < 0 ||
        receivedCents < 0 ||
        receivedCents > totalCents ||
        costCents < 0) {
      throw LegacySalesAuditException(
        'A venda $legacyId possui valores financeiros inválidos.',
      );
    }

    final findings = <String>[];
    final referencedName = clientNamesById[clientLegacyId];
    if (referencedName == null) {
      if (clientLegacyId == 0 &&
          customerName.isEmpty &&
          customerPhone.isEmpty) {
        findings.add('cliente_sintetico_consumidor_final');
      } else {
        findings.add('cliente_referenciado_ausente');
      }
    } else if (referencedName.trim() != customerName.trim()) {
      findings.add('nome_cliente_divergente');
    }
    if (customerName != customerName.trim()) {
      findings.add('nome_cliente_com_espaco_de_borda');
    }
    if (description.isEmpty) {
      findings.add('descricao_vazia');
    }
    if (notes != notes.trim()) {
      findings.add('observacao_com_espaco_de_borda');
    }
    if (receivedCents < totalCents) {
      findings.add('parcelamento_requer_revisao_manual');
    }
    if (year !=
        DateTime.fromMillisecondsSinceEpoch(saleEpoch, isUtc: true).year) {
      findings.add('ano_u_diverge_ano_z_utc');
    }
    if (createdEpoch < saleEpoch) {
      findings.add('timestamp_v_anterior_z');
    }

    return LegacySalesAuditSale._(
      sourceIndex: index + 1,
      raw: Map.unmodifiable(raw),
      legacyId: legacyId,
      clientLegacyId: clientLegacyId,
      year: year,
      createdEpoch: createdEpoch,
      saleEpoch: saleEpoch,
      totalCents: totalCents,
      receivedCents: receivedCents,
      costCents: costCents,
      description: description,
      customerName: customerName,
      customerPhone: customerPhone,
      notes: notes,
      findings: List.unmodifiable(findings),
    );
  }

  final int sourceIndex;
  final Map<String, dynamic> raw;
  final int legacyId;
  final int clientLegacyId;
  final int year;
  final int createdEpoch;
  final int saleEpoch;
  final int totalCents;
  final int receivedCents;
  final int costCents;
  final String description;
  final String customerName;
  final String customerPhone;
  final String notes;
  final List<String> findings;

  int get balanceCents => totalCents - receivedCents;
}

class LegacySalesRemoteSnapshot {
  const LegacySalesRemoteSnapshot({
    required this.clients,
    required this.products,
    required this.sales,
    required this.items,
    required this.installments,
  });

  final List<Map<String, dynamic>> clients;
  final List<Map<String, dynamic>> products;
  final List<Map<String, dynamic>> sales;
  final List<Map<String, dynamic>> items;
  final List<Map<String, dynamic>> installments;
}

class LegacySalesAuditResult {
  const LegacySalesAuditResult({
    required this.fullReport,
    required this.summary,
    required this.anomalyRows,
    required this.installmentRows,
  });

  final Map<String, dynamic> fullReport;
  final Map<String, dynamic> summary;
  final List<List<Object?>> anomalyRows;
  final List<List<Object?>> installmentRows;
}

LegacySalesAuditResult auditLegacySales({
  required LegacySalesAuditDocument document,
  required String empresaId,
  LegacySalesRemoteSnapshot? remote,
  DateTime? auditedAt,
}) {
  final migrationPlan = buildLegacyMigrationPlan(document.source);
  final projectedSales = <int, LegacyMigrationVenda>{
    for (final sale in migrationPlan.vendas) sale.legacyId: sale,
  };
  final projectedItems = <int, LegacyMigrationItem>{
    for (final item in migrationPlan.itens) item.vendaLegacyId: item,
  };
  final projectedInstallments = <int, LegacyMigrationParcela>{
    for (final installment in migrationPlan.parcelas)
      installment.vendaLegacyId: installment,
  };
  final remoteIndex = remote == null
      ? null
      : _RemoteIndex(remote: remote, empresaId: empresaId);

  final findingCounts = <String, int>{};
  final salesReport = <Map<String, dynamic>>[];
  final anomalyRows = <List<Object?>>[];
  final installmentRows = <List<Object?>>[];
  var totalCents = 0;
  var receivedCents = 0;
  var costCents = 0;
  var remoteMatches = 0;
  var remoteDivergences = 0;

  for (final sale in document.sales) {
    totalCents += sale.totalCents;
    receivedCents += sale.receivedCents;
    costCents += sale.costCents;
    for (final finding in sale.findings) {
      findingCounts[finding] = (findingCounts[finding] ?? 0) + 1;
      anomalyRows.add([
        sale.sourceIndex,
        sale.legacyId,
        finding,
        sale.clientLegacyId,
        sale.customerName,
        sale.description,
      ]);
    }

    final projection = projectedSales[sale.legacyId]!;
    final item = projectedItems[sale.legacyId]!;
    final installment = projectedInstallments[sale.legacyId];
    final remoteComparison = remoteIndex?.compare(
      source: sale,
      projection: projection,
      item: item,
      installment: installment,
    );
    if (remoteComparison != null) {
      if (remoteComparison['status'] == 'projection_matches_current') {
        remoteMatches++;
      } else {
        remoteDivergences++;
      }
    }

    if (sale.balanceCents > 0) {
      final remoteInstallment = remoteIndex?.installmentForLegacySale(
        sale.legacyId,
      );
      installmentRows.add([
        sale.sourceIndex,
        sale.legacyId,
        sale.clientLegacyId,
        sale.customerName,
        centsToDouble(sale.totalCents),
        centsToDouble(sale.receivedCents),
        centsToDouble(sale.balanceCents),
        brasiliaIsoFromEpochMillis(sale.saleEpoch),
        remoteInstallment?['data_vencimento'],
        remoteInstallment?['valor'],
        sale.description,
      ]);
    }

    salesReport.add({
      'source_index': sale.sourceIndex,
      'legacy_id': sale.legacyId,
      'raw': sale.raw,
      'findings': sale.findings,
      'projection': {
        'cliente_legacy_id': projection.clienteLegacyId,
        'data_venda': projection.dataVenda,
        'valor_total': centsToDouble(projection.valorTotalCentavos),
        'valor_entrada': centsToDouble(projection.valorEntradaCentavos),
        'tipo_pagamento': projection.possuiSaldo ? 'fiado' : 'a_vista',
        'item': {
          'produto_identity': item.produtoIdentity,
          'quantidade': 1,
          'preco_unitario': centsToDouble(item.precoUnitarioCentavos),
          'custo_unitario': centsToDouble(item.custoUnitarioCentavos),
        },
        'parcela': installment == null
            ? null
            : {
                'numero_parcela': 1,
                'valor': centsToDouble(installment.valorCentavos),
                'data_vencimento': installment.dataVencimento,
                'status': 'pendente',
                'proveniencia': 'inferida_z_mais_30_dias',
              },
      },
      'remote_comparison': remoteComparison ?? {'status': 'not_checked'},
    });
  }

  final summary = <String, dynamic>{
    'schema_version': 1,
    'source_sha256': document.sourceSha256,
    'source_bytes': document.sourceBytes,
    'sales_count': document.sales.length,
    'clients_count': document.clientNamesById.length,
    'products_count': (document.source['products'] as List).length,
    'legacy_id_unique_count':
        document.sales.map((sale) => sale.legacyId).toSet().length,
    'total_cents': totalCents,
    'received_cents': receivedCents,
    'balance_cents': totalCents - receivedCents,
    'cost_cents': costCents,
    'finding_counts': Map.fromEntries(
      findingCounts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    ),
    'remote_checked': remote != null,
    'remote_projection_matches': remoteMatches,
    'remote_projection_divergences': remoteDivergences,
  };

  return LegacySalesAuditResult(
    fullReport: {
      'schema_version': 1,
      'audited_at': (auditedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'empresa_id': empresaId,
      'source': {
        'sha256': document.sourceSha256,
        'bytes': document.sourceBytes,
        'top_level_keys': document.source.keys.toList(),
      },
      'field_catalog': _fieldCatalog,
      'summary': summary,
      'sales': salesReport,
    },
    summary: summary,
    anomalyRows: anomalyRows,
    installmentRows: installmentRows,
  );
}

const _fieldCatalog = <String, Map<String, String>>{
  'u': {
    'interpretation': 'ano associado ao timestamp v; semântica não comprovada',
    'normalized_projection': 'não persistido',
  },
  'v': {
    'interpretation': 'timestamp Epoch v; semântica não comprovada',
    'normalized_projection': 'texto acrescentado em vendas.observacoes',
  },
  'w': {
    'interpretation': 'valor total',
    'normalized_projection': 'vendas.valor_total e item.preco_unitario',
  },
  'x': {
    'interpretation': 'valor recebido ou entrada',
    'normalized_projection': 'vendas.valor_entrada',
  },
  'y': {
    'interpretation': 'descrição livre da venda',
    'normalized_projection': 'produto histórico derivado',
  },
  'z': {
    'interpretation': 'timestamp Epoch da data da venda',
    'normalized_projection': 'vendas.data_venda',
  },
  'A': {
    'interpretation': 'ID legado do cliente',
    'normalized_projection': 'vendas.cliente_id por clientes.legacy_id',
  },
  'B': {
    'interpretation': 'nome histórico armazenado na venda',
    'normalized_projection': 'não persistido para clientes existentes',
  },
  'C': {
    'interpretation': 'telefone histórico armazenado na venda',
    'normalized_projection': 'não persistido para clientes existentes',
  },
  'D': {
    'interpretation': 'custo da venda',
    'normalized_projection': 'item.custo_unitario',
  },
  'E': {
    'interpretation': 'observação livre da venda',
    'normalized_projection': 'vendas.observacoes após trim',
  },
  'q': {
    'interpretation': 'ID legado da venda',
    'normalized_projection': 'vendas.legacy_id',
  },
};

class _RemoteIndex {
  _RemoteIndex({
    required LegacySalesRemoteSnapshot remote,
    required this.empresaId,
  })  : clientsByLegacyId = {
          for (final row in remote.clients)
            if (_nullableInteger(row['legacy_id']) != null)
              _nullableInteger(row['legacy_id'])!: row,
        },
        productsByIdentity = {
          for (final row in remote.products)
            if (_string(row['categoria']) == legacyMigrationProductCategory &&
                _string(row['fornecedor']) == legacyMigrationProductSupplier)
              legacyProductIdentity(_string(row['nome'])): row,
        },
        salesByLegacyId = {
          for (final row in remote.sales)
            if (_nullableInteger(row['legacy_id']) != null)
              _nullableInteger(row['legacy_id'])!: row,
        },
        itemsBySaleId = _groupBySale(remote.items),
        installmentsBySaleId = _groupBySale(remote.installments);

  final String empresaId;
  final Map<int, Map<String, dynamic>> clientsByLegacyId;
  final Map<String, Map<String, dynamic>> productsByIdentity;
  final Map<int, Map<String, dynamic>> salesByLegacyId;
  final Map<String, List<Map<String, dynamic>>> itemsBySaleId;
  final Map<String, List<Map<String, dynamic>>> installmentsBySaleId;

  Map<String, dynamic> compare({
    required LegacySalesAuditSale source,
    required LegacyMigrationVenda projection,
    required LegacyMigrationItem item,
    required LegacyMigrationParcela? installment,
  }) {
    final checks = <String, bool>{};
    final saleRow = salesByLegacyId[source.legacyId];
    if (saleRow == null) {
      return {
        'status': 'missing_remote_sale',
        'checks': const <String, bool>{},
      };
    }

    final expectedClient = clientsByLegacyId[projection.clienteLegacyId];
    final saleId = _string(saleRow['id']);
    checks['empresa_id'] = _string(saleRow['empresa_id']) == empresaId;
    checks['legacy_id_q'] =
        _nullableInteger(saleRow['legacy_id']) == source.legacyId;
    checks['cliente_por_A'] = expectedClient != null &&
        _string(saleRow['cliente_id']) == _string(expectedClient['id']);
    checks['data_venda_z'] =
        sameInstant(saleRow['data_venda'], projection.dataVenda);
    checks['valor_total_w'] =
        _moneyCents(saleRow['valor_total']) == source.totalCents;
    checks['valor_entrada_x'] =
        _moneyCents(saleRow['valor_entrada']) == source.receivedCents;
    checks['desconto_derivado'] = _moneyCents(saleRow['desconto']) == 0;
    checks['tipo_pagamento_derivado'] = _string(saleRow['tipo_pagamento']) ==
        (projection.possuiSaldo ? 'fiado' : 'a_vista');
    checks['observacoes_v_e_E'] =
        _string(saleRow['observacoes']) == projection.observacoes;

    final itemRows = itemsBySaleId[saleId] ?? const [];
    checks['item_unico_derivado'] = itemRows.length == 1;
    if (itemRows.length == 1) {
      final itemRow = itemRows.single;
      final expectedProduct = productsByIdentity[item.produtoIdentity];
      checks['item_produto_y'] = expectedProduct != null &&
          _string(itemRow['produto_id']) == _string(expectedProduct['id']);
      checks['item_quantidade_derivada'] =
          _nullableInteger(itemRow['quantidade']) == 1;
      checks['item_preco_w'] =
          _moneyCents(itemRow['preco_unitario']) == source.totalCents;
      checks['item_custo_D'] =
          _moneyCents(itemRow['custo_unitario']) == source.costCents;
    }

    final installmentRows = installmentsBySaleId[saleId] ?? const [];
    if (installment == null) {
      checks['sem_parcela_quitada'] = installmentRows.isEmpty;
    } else {
      checks['parcela_unica_inferida'] = installmentRows.length == 1;
      if (installmentRows.length == 1) {
        final row = installmentRows.single;
        checks['parcela_valor_saldo'] =
            _moneyCents(row['valor']) == source.balanceCents;
        checks['parcela_vencimento_inferido'] = sameCalendarDate(
            row['data_vencimento'], installment.dataVencimento);
        checks['parcela_status_inferido'] =
            _string(row['status']) == 'pendente' &&
                row['data_pagamento'] == null;
      }
    }

    final matches = checks.values.every((value) => value);
    return {
      'status': matches
          ? 'projection_matches_current'
          : 'projection_diverges_from_current',
      'checks': checks,
    };
  }

  Map<String, dynamic>? installmentForLegacySale(int legacyId) {
    final sale = salesByLegacyId[legacyId];
    if (sale == null) return null;
    final rows = installmentsBySaleId[_string(sale['id'])] ?? const [];
    return rows.length == 1 ? rows.single : null;
  }
}

Map<String, List<Map<String, dynamic>>> _groupBySale(
  List<Map<String, dynamic>> rows,
) {
  final result = <String, List<Map<String, dynamic>>>{};
  for (final row in rows) {
    final saleId = _string(row['venda_id']);
    if (saleId.isEmpty) continue;
    result.putIfAbsent(saleId, () => []).add(row);
  }
  return result;
}

void _requireExactKeys(
  Map<String, dynamic> row,
  Set<String> expected,
  String entity,
  int position,
) {
  final actual = row.keys.toSet();
  if (actual.length != expected.length ||
      !actual.containsAll(expected) ||
      !expected.containsAll(actual)) {
    throw LegacySalesAuditException(
      'O $entity na posição $position não possui exatamente as chaves esperadas.',
    );
  }
}

int _requireInteger(Object? value, String field) {
  final parsed = value is num ? value : num.tryParse('$value');
  if (parsed == null || !parsed.isFinite || parsed != parsed.roundToDouble()) {
    throw LegacySalesAuditException('O campo $field deve ser inteiro.');
  }
  return parsed.toInt();
}

int _requireEpoch(Object? value, String field) {
  final parsed = _requireInteger(value, field);
  try {
    DateTime.fromMillisecondsSinceEpoch(parsed, isUtc: true);
  } on ArgumentError {
    throw LegacySalesAuditException('O campo $field possui Epoch inválido.');
  }
  return parsed;
}

int _requireMoney(Object? value, String field) {
  final parsed = value is num ? value : num.tryParse('$value');
  if (parsed == null || !parsed.isFinite) {
    throw LegacySalesAuditException('O campo $field deve ser monetário.');
  }
  final cents = moneyToCents(parsed);
  if ((parsed.toDouble() * 100 - cents).abs() > 0.000001) {
    throw LegacySalesAuditException(
      'O campo $field possui mais de duas casas decimais.',
    );
  }
  return cents;
}

String _requireString(Object? value, String field) {
  if (value is! String) {
    throw LegacySalesAuditException('O campo $field deve ser texto.');
  }
  return value;
}

String _string(Object? value) => value?.toString() ?? '';

int? _nullableInteger(Object? value) {
  if (value == null) return null;
  final parsed = value is num ? value : num.tryParse('$value');
  if (parsed == null || !parsed.isFinite || parsed != parsed.roundToDouble()) {
    return null;
  }
  return parsed.toInt();
}

int _moneyCents(Object? value) {
  final parsed = value is num ? value : num.tryParse('$value');
  return parsed == null || !parsed.isFinite ? -1 : moneyToCents(parsed);
}
