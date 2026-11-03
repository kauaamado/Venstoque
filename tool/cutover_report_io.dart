import 'dart:convert';
import 'dart:io';

import 'cutover_report_core.dart';

const cutoverTotalsFile = 'totais.json';
const cutoverBalancesFile = 'saldos_clientes.csv';

/// Apaga saídas antigas para que um relatório obsoleto nunca seja confundido
/// com o resultado da execução atual.
Future<void> clearCutoverOutputs(String directory) async {
  for (final name in const [cutoverTotalsFile, cutoverBalancesFile]) {
    for (final path in ['$directory/$name', '$directory/$name.tmp']) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }
}

/// Grava cada saída em `<nome>.tmp` e renomeia para o nome final.
Future<void> writeCutoverOutputs(
  String directory,
  CutoverReport report,
  Map<String, dynamic> totaisJson,
) async {
  await Directory(directory).create(recursive: true);
  final outputs = {
    cutoverTotalsFile: const JsonEncoder.withIndent('  ').convert(totaisJson),
    cutoverBalancesFile: report.toCsv(),
  };
  for (final entry in outputs.entries) {
    final temp = File('$directory/${entry.key}.tmp');
    await temp.writeAsString(entry.value);
    await temp.rename('$directory/${entry.key}');
  }
}
