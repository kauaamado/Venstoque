import 'legacy_migration_core.dart';

/// Dados remotos inválidos: o relatório não pode ser gerado.
class CutoverReportDataException implements Exception {
  const CutoverReportDataException(this.message);

  final String message;

  @override
  String toString() => 'CutoverReportDataException: $message';
}

class CutoverTotals {
  const CutoverTotals({
    required this.clientes,
    required this.vendas,
    required this.itens,
    required this.parcelasPendentes,
    required this.valorVendidoCentavos,
    required this.aReceberCentavos,
  });

  final int clientes;
  final int vendas;
  final int itens;
  final int parcelasPendentes;
  final int valorVendidoCentavos;
  final int aReceberCentavos;

  Map<String, int> toJson() => {
        'clientes': clientes,
        'vendas': vendas,
        'itens': itens,
        'parcelas_pendentes': parcelasPendentes,
        'valor_vendido_centavos': valorVendidoCentavos,
        'a_receber_centavos': aReceberCentavos,
      };

  bool sameAs(CutoverTotals other) {
    final mine = toJson();
    final theirs = other.toJson();
    return mine.keys.every((key) => mine[key] == theirs[key]);
  }
}

class CutoverClientBalance {
  const CutoverClientBalance({
    required this.legacyId,
    required this.nome,
    required this.esperadoCentavos,
    required this.remotoCentavos,
  });

  final int legacyId;
  final String nome;
  final int esperadoCentavos;
  final int remotoCentavos;

  bool get confere => esperadoCentavos == remotoCentavos;
}

class CutoverReport {
  const CutoverReport({
    required this.esperado,
    required this.remoto,
    required this.saldos,
  });

  final CutoverTotals esperado;
  final CutoverTotals remoto;
  final List<CutoverClientBalance> saldos;

  bool get confere =>
      esperado.sameAs(remoto) && saldos.every((saldo) => saldo.confere);

  String toCsv() {
    final buffer = StringBuffer('\u{FEFF}')
      ..write('legacy_id;cliente;saldo_legado;saldo_venstoque;confere\n');
    for (final saldo in saldos) {
      buffer
        ..write(saldo.legacyId)
        ..write(';')
        ..write(_csvField(saldo.nome))
        ..write(';')
        ..write(_formatCents(saldo.esperadoCentavos))
        ..write(';')
        ..write(_formatCents(saldo.remotoCentavos))
        ..write(';')
        ..write(saldo.confere ? 'sim' : 'nao')
        ..write('\n');
    }
    return buffer.toString();
  }

  /// Contém somente totais e contagens; nomes de clientes ficam apenas no CSV.
  Map<String, dynamic> toJson() => {
        'confere': confere,
        'esperado': esperado.toJson(),
        'remoto': remoto.toJson(),
        'clientes_com_saldo': saldos.length,
        'clientes_divergentes': saldos.where((s) => !s.confere).length,
      };
}

CutoverReport buildCutoverReport({
  required LegacyMigrationPlan plan,
  required List<Map<String, dynamic>> clientes,
  required List<Map<String, dynamic>> vendas,
  required List<Map<String, dynamic>> itens,
  required List<Map<String, dynamic>> parcelas,
}) {
  final esperado = CutoverTotals(
    clientes: plan.clientes.length,
    vendas: plan.vendas.length,
    itens: plan.itens.length,
    parcelasPendentes: plan.parcelas.length,
    valorVendidoCentavos:
        plan.vendas.fold(0, (sum, venda) => sum + venda.valorTotalCentavos),
    aReceberCentavos:
        plan.parcelas.fold(0, (sum, parcela) => sum + parcela.valorCentavos),
  );

  final clientesAtivos = _active(clientes);
  final vendasAtivas = _active(vendas);
  final itensAtivos = _active(itens);
  final parcelasAtivas = _active(parcelas);
  final pendentes =
      parcelasAtivas.where((row) => row['status'] == 'pendente').toList();

  final remoto = CutoverTotals(
    clientes: clientesAtivos.length,
    vendas: vendasAtivas.length,
    itens: itensAtivos.length,
    parcelasPendentes: pendentes.length,
    valorVendidoCentavos:
        vendasAtivas.fold(0, (sum, row) => sum + _cents(row['valor_total'])),
    aReceberCentavos:
        pendentes.fold(0, (sum, row) => sum + _cents(row['valor'])),
  );

  final esperadoPorCliente = <int, int>{};
  final clienteDaVendaLegada = {
    for (final venda in plan.vendas) venda.legacyId: venda.clienteLegacyId,
  };
  for (final parcela in plan.parcelas) {
    final clienteId = clienteDaVendaLegada[parcela.vendaLegacyId];
    if (clienteId == null) continue;
    esperadoPorCliente[clienteId] =
        (esperadoPorCliente[clienteId] ?? 0) + parcela.valorCentavos;
  }

  final legacyIdPorClienteRemoto = <String, int>{};
  for (final row in clientesAtivos) {
    final id = row['id']?.toString();
    final legacyId = _toInt(row['legacy_id']);
    if (id != null && legacyId != null) legacyIdPorClienteRemoto[id] = legacyId;
  }
  final clienteDaVendaRemota = <String, String>{};
  for (final row in vendasAtivas) {
    final id = row['id']?.toString();
    final clienteId = row['cliente_id']?.toString();
    if (id != null && clienteId != null) clienteDaVendaRemota[id] = clienteId;
  }
  final remotoPorCliente = <int, int>{};
  for (final row in pendentes) {
    final clienteId = clienteDaVendaRemota[row['venda_id']?.toString()];
    final legacyId =
        clienteId == null ? null : legacyIdPorClienteRemoto[clienteId];
    if (legacyId == null) continue;
    remotoPorCliente[legacyId] =
        (remotoPorCliente[legacyId] ?? 0) + _cents(row['valor']);
  }

  final nomes = {
    for (final cliente in plan.clientes) cliente.legacyId: cliente.nome,
  };
  for (final row in clientesAtivos) {
    final legacyId = _toInt(row['legacy_id']);
    if (legacyId != null && !nomes.containsKey(legacyId)) {
      nomes[legacyId] = row['nome']?.toString() ?? '';
    }
  }

  final ids = {...esperadoPorCliente.keys, ...remotoPorCliente.keys};
  final saldos = [
    for (final id in ids)
      if ((esperadoPorCliente[id] ?? 0) > 0 || (remotoPorCliente[id] ?? 0) > 0)
        CutoverClientBalance(
          legacyId: id,
          nome: nomes[id] ?? '',
          esperadoCentavos: esperadoPorCliente[id] ?? 0,
          remotoCentavos: remotoPorCliente[id] ?? 0,
        ),
  ]..sort((a, b) {
      final byName = a.nome.compareTo(b.nome);
      return byName != 0 ? byName : a.legacyId.compareTo(b.legacyId);
    });

  return CutoverReport(esperado: esperado, remoto: remoto, saldos: saldos);
}

List<Map<String, dynamic>> _active(List<Map<String, dynamic>> rows) =>
    rows.where((row) => row['deleted_at'] == null).toList();

int _cents(Object? value) {
  if (value is num) return moneyToCents(value);
  if (value is String) {
    final parsed = num.tryParse(value.trim());
    if (parsed != null) return moneyToCents(parsed);
  }
  throw const CutoverReportDataException('Valor monetário remoto inválido.');
}

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String _formatCents(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final text = '${abs ~/ 100},${(abs % 100).toString().padLeft(2, '0')}';
  return negative ? '-$text' : text;
}

String _csvField(String value) {
  // Prefixa ' para impedir que planilhas interpretem o nome como fórmula.
  final safe = RegExp(r'^[=+\-@]').hasMatch(value) ? "'$value" : value;
  if (safe.contains(';') ||
      safe.contains('"') ||
      safe.contains('\n') ||
      safe.contains('\r')) {
    return '"${safe.replaceAll('"', '""')}"';
  }
  return safe;
}
