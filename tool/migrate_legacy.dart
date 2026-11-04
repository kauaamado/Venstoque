import 'dart:convert';
import 'dart:io';

import 'package:supabase/supabase.dart';

import 'legacy_migration_core.dart';
import 'legacy_migration_guards.dart';
import 'supabase_legacy_gateway.dart';

const _defaultInput = 'lib/data/db.json';
const _defaultEnvironment = '.env.migration';
const _defaultReport = 'build/legacy_migration_report.json';

Future<void> main(List<String> arguments) async {
  SupabaseClient? client;
  try {
    final options = _CliOptions.parse(arguments);
    final source = await _readSource(options.inputPath);
    final plan = buildLegacyMigrationPlan(source);
    final environment = await _readEnvironment(options.environmentPath);
    final supabaseUrl = _requiredEnvironment(environment, 'SUPABASE_URL');
    final serviceRoleKey =
        _requiredEnvironment(environment, 'SUPABASE_SERVICE_ROLE_KEY');
    final projectRef = projectRefFromUrl(supabaseUrl);
    final sourceSha256 = await sha256OfFile(options.inputPath);
    if (options.apply) {
      assertApplyGuards(
        actualRef: projectRef,
        confirmedRef: options.confirmProject,
        actualSha256: sourceSha256,
        confirmedSha256: options.confirmSha256,
      );
    }
    stdout.writeln('Projeto: $projectRef');
    stdout.writeln('SHA-256: $sourceSha256');
    client = SupabaseClient(supabaseUrl, serviceRoleKey);
    final runner = LegacyMigrationRunner(
      SupabaseLegacyMigrationGateway(client),
    );
    final report = await runner.run(
      plan: plan,
      empresaId: options.empresaId,
      apply: options.apply,
      requireEmpty: options.requireEmpty,
      sourceSha256: sourceSha256,
      projectRef: projectRef,
    );
    await _writeReport(options.reportPath, report.toJson());
    stdout.writeln(
      options.apply
          ? 'Migração concluída. Relatório: ${options.reportPath}'
          : 'Validação concluída sem escrita. Relatório: ${options.reportPath}',
    );
  } on LegacyMigrationExecutionException catch (error) {
    await _writeReport(
        _reportPathFromArguments(arguments), error.report.toJson());
    stderr.writeln(error.message);
    exitCode = 1;
  } on LegacyMigrationException catch (error) {
    stderr.writeln('Migração não executada: ${error.message}');
    exitCode = 2;
  } on FileSystemException catch (error) {
    stderr.writeln(
        'Não foi possível acessar um arquivo da migração: ${error.message}');
    exitCode = 2;
  } on FormatException {
    stderr.writeln('O arquivo de dados ou ambiente possui formato inválido.');
    exitCode = 2;
  } on PostgrestException catch (error) {
    // Código e mensagem do PostgREST ajudam a diagnosticar sem expor dados;
    // `details` pode conter valores de linhas e fica de fora.
    stderr.writeln('A migração foi interrompida antes de gravar. '
        'Erro do Supabase: código ${error.code ?? '-'}: ${error.message}');
    stderr.writeln(
        'Se for um erro temporário (por exemplo PGRST002), aguarde um minuto '
        'e rode o mesmo comando de novo.');
    exitCode = 1;
  } catch (error) {
    stderr.writeln(
        'A migração foi interrompida. Consulte o relatório e o erro do Supabase.');
    stderr.writeln(error.runtimeType);
    exitCode = 1;
  } finally {
    await client?.dispose();
    exit(exitCode);
  }
}

String _reportPathFromArguments(List<String> arguments) {
  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    if (argument == '--report' && index + 1 < arguments.length) {
      return arguments[index + 1];
    }
    if (argument.startsWith('--report=')) {
      return argument.substring('--report='.length);
    }
  }
  return _defaultReport;
}

class _CliOptions {
  const _CliOptions({
    required this.apply,
    required this.empresaId,
    required this.inputPath,
    required this.environmentPath,
    required this.reportPath,
    required this.requireEmpty,
    required this.confirmProject,
    required this.confirmSha256,
  });

  final bool apply;
  final String empresaId;
  final String inputPath;
  final String environmentPath;
  final String reportPath;
  final bool requireEmpty;
  final String? confirmProject;
  final String? confirmSha256;

  static _CliOptions parse(List<String> arguments) {
    var apply = false;
    var dryRun = false;
    String? empresaId;
    var inputPath = _defaultInput;
    var environmentPath = _defaultEnvironment;
    var reportPath = _defaultReport;
    var requireEmpty = false;
    String? confirmProject;
    String? confirmSha256;

    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      switch (argument) {
        case '--apply':
          apply = true;
          break;
        case '--dry-run':
          dryRun = true;
          break;
        case '--empresa-id':
          empresaId = _nextValue(arguments, ++index, '--empresa-id');
          break;
        case '--input':
          inputPath = _nextValue(arguments, ++index, '--input');
          break;
        case '--env':
          environmentPath = _nextValue(arguments, ++index, '--env');
          break;
        case '--report':
          reportPath = _nextValue(arguments, ++index, '--report');
          break;
        case '--require-empty':
          requireEmpty = true;
          break;
        case '--confirm-project':
          confirmProject = _nextValue(arguments, ++index, '--confirm-project');
          break;
        case '--confirm-sha256':
          confirmSha256 = _nextValue(arguments, ++index, '--confirm-sha256');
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
          } else if (argument.startsWith('--report=')) {
            reportPath = argument.substring('--report='.length);
          } else if (argument.startsWith('--confirm-project=')) {
            confirmProject = argument.substring('--confirm-project='.length);
          } else if (argument.startsWith('--confirm-sha256=')) {
            confirmSha256 = argument.substring('--confirm-sha256='.length);
          } else {
            throw LegacyMigrationException(
                'Argumento não reconhecido. Use --help.');
          }
      }
    }

    if (apply && dryRun) {
      throw LegacyMigrationException(
          'Use apenas uma opção: --dry-run ou --apply.');
    }
    if (empresaId == null || !_isUuid(empresaId)) {
      throw LegacyMigrationException('Informe um UUID válido em --empresa-id.');
    }
    return _CliOptions(
      apply: apply,
      empresaId: empresaId,
      inputPath: inputPath,
      environmentPath: environmentPath,
      reportPath: reportPath,
      requireEmpty: requireEmpty,
      confirmProject: confirmProject,
      confirmSha256: confirmSha256,
    );
  }
}

Future<Map<String, dynamic>> _readSource(String path) async {
  final content = await File(path).readAsString();
  final value = jsonDecode(content);
  if (value is! Map) {
    throw const FormatException('A raiz do JSON deve ser um objeto.');
  }
  return Map<String, dynamic>.from(value);
}

Future<Map<String, String>> _readEnvironment(String path) async {
  final environment = <String, String>{};
  final lines = await File(path).readAsLines();
  for (final rawLine in lines) {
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

String _requiredEnvironment(Map<String, String> environment, String key) {
  final value = environment[key]?.trim();
  if (value == null || value.isEmpty) {
    throw LegacyMigrationException(
        'A variável $key é obrigatória em .env.migration.');
  }
  return value;
}

Future<void> _writeReport(String path, Map<String, dynamic> report) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(report));
}

String _nextValue(List<String> arguments, int index, String option) {
  if (index >= arguments.length || arguments[index].startsWith('--')) {
    throw LegacyMigrationException('A opção $option exige um valor.');
  }
  return arguments[index];
}

bool _isUuid(String value) => RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);

void _printUsage() {
  stdout.writeln('Uso: dart run tool/migrate_legacy.dart '
      '--empresa-id <UUID> [--dry-run | --apply] '
      '[--input caminho] [--env caminho] [--report caminho] '
      '[--require-empty] [--confirm-project <ref>] '
      '[--confirm-sha256 <hash>]\n'
      'Com --apply, --confirm-project e --confirm-sha256 são obrigatórios.');
}
