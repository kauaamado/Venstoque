import 'dart:convert';
import 'dart:io';

import 'package:supabase/supabase.dart';

import 'cutover_report_core.dart';
import 'cutover_report_io.dart';
import 'legacy_migration_core.dart';
import 'legacy_migration_guards.dart';
import 'supabase_legacy_gateway.dart';

const _defaultInput = 'lib/data/db.json';
const _defaultOutput = 'build/cutover';

/// Relatório somente leitura: compara o export legado com o tenant remoto.
/// Códigos de saída: 0 confere, 1 divergência (relatório gravado), 2 erro de
/// uso (argumentos/ambiente/arquivos), 3 relatório não gerado (falha remota ou
/// dados remotos inválidos). Saídas antigas são apagadas antes de qualquer
/// chamada remota.
Future<void> main(List<String> arguments) async {
  SupabaseClient? client;
  try {
    final options = _Options.parse(arguments);
    await clearCutoverOutputs(options.outputPath);
    final content = await File(options.inputPath).readAsString();
    final decoded = jsonDecode(content);
    if (decoded is! Map) {
      throw const FormatException('A raiz do JSON deve ser um objeto.');
    }
    final plan = buildLegacyMigrationPlan(Map<String, dynamic>.from(decoded));
    final environment = await _readEnvironment(options.environmentPath);
    final supabaseUrl = _required(environment, 'SUPABASE_URL');
    final serviceRoleKey = _required(environment, 'SUPABASE_SERVICE_ROLE_KEY');
    final projectRef = projectRefFromUrl(supabaseUrl);
    final sourceSha256 = await sha256OfFile(options.inputPath);

    client = SupabaseClient(supabaseUrl, serviceRoleKey);
    final gateway = SupabaseLegacyMigrationGateway(client);
    final CutoverReport report;
    try {
      report = buildCutoverReport(
        plan: plan,
        clientes: await gateway.fetchClientes(options.empresaId),
        vendas: await gateway.fetchVendas(options.empresaId),
        itens: await gateway.fetchItensVenda(options.empresaId),
        parcelas: await gateway.fetchParcelas(options.empresaId),
      );
    } on CutoverReportDataException {
      rethrow;
    } catch (_) {
      throw const _RemoteFetchException();
    }

    final directory = Directory(options.outputPath);
    final totals = {
      'project_ref': projectRef,
      'source_sha256': sourceSha256,
      'gerado_em': DateTime.now().toUtc().toIso8601String(),
      ...report.toJson(),
    };
    await writeCutoverOutputs(directory.path, report, totals);

    stdout.writeln('Projeto: $projectRef');
    _printTotals('Esperado', report.esperado);
    _printTotals('Remoto', report.remoto);
    stdout.writeln('Relatório gravado em ${directory.path}');
    stdout.writeln(report.confere ? 'CONFERE' : 'DIVERGENTE');
    exitCode = report.confere ? 0 : 1;
  } on _RemoteFetchException {
    stderr.writeln('Relatório não gerado: falha ao ler dados do Supabase.');
    exitCode = 3;
  } on CutoverReportDataException catch (error) {
    stderr.writeln('Relatório não gerado: ${error.message}');
    exitCode = 3;
  } on LegacyMigrationException catch (error) {
    stderr.writeln('Relatório não gerado: ${error.message}');
    exitCode = 2;
  } on FileSystemException catch (error) {
    stderr.writeln('Não foi possível acessar um arquivo: ${error.message}');
    exitCode = 2;
  } on FormatException {
    stderr.writeln('O arquivo de dados ou ambiente possui formato inválido.');
    exitCode = 2;
  } catch (error) {
    stderr.writeln('Relatório não gerado: erro inesperado.');
    stderr.writeln(error.runtimeType);
    exitCode = 3;
  } finally {
    await client?.dispose();
    exit(exitCode);
  }
}

class _RemoteFetchException implements Exception {
  const _RemoteFetchException();
}

void _printTotals(String label, CutoverTotals totals) {
  final json = totals.toJson();
  stdout.writeln(
    '$label: ${json.entries.map((e) => '${e.key}=${e.value}').join(' ')}',
  );
}

class _Options {
  const _Options({
    required this.empresaId,
    required this.inputPath,
    required this.environmentPath,
    required this.outputPath,
  });

  final String empresaId;
  final String inputPath;
  final String environmentPath;
  final String outputPath;

  static _Options parse(List<String> arguments) {
    String? empresaId;
    var inputPath = _defaultInput;
    String? environmentPath;
    var outputPath = _defaultOutput;
    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      String value(String name) {
        if (argument.startsWith('$name=')) {
          return argument.substring(name.length + 1);
        }
        index++;
        if (index >= arguments.length || arguments[index].startsWith('--')) {
          throw LegacyMigrationException('A opção $name exige um valor.');
        }
        return arguments[index];
      }

      final name = argument.split('=').first;
      switch (name) {
        case '--empresa-id':
          empresaId = value(name);
        case '--input':
          inputPath = value(name);
        case '--env':
          environmentPath = value(name);
        case '--output':
          outputPath = value(name);
        case '--help':
        case '-h':
          stdout.writeln('Uso: dart run tool/cutover_report.dart '
              '--empresa-id <UUID> --env <arquivo> [--input caminho] '
              '[--output build/cutover]');
          exit(0);
        default:
          throw LegacyMigrationException(
              'Argumento não reconhecido. Use --help.');
      }
    }
    if (empresaId == null || !_isUuid(empresaId)) {
      throw LegacyMigrationException('Informe um UUID válido em --empresa-id.');
    }
    if (environmentPath == null) {
      throw LegacyMigrationException('Informe o arquivo de ambiente em --env.');
    }
    return _Options(
      empresaId: empresaId,
      inputPath: inputPath,
      environmentPath: environmentPath,
      outputPath: outputPath,
    );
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
    if ((value.startsWith('"') && value.endsWith('"')) ||
        (value.startsWith("'") && value.endsWith("'"))) {
      value = value.substring(1, value.length - 1);
    }
    environment[key] = value;
  }
  return environment;
}

String _required(Map<String, String> environment, String key) {
  final value = environment[key]?.trim();
  if (value == null || value.isEmpty) {
    throw LegacyMigrationException(
        'A variável $key é obrigatória no ambiente.');
  }
  return value;
}

bool _isUuid(String value) => RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
