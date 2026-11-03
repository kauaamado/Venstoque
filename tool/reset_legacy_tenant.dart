import 'dart:io';

import 'package:supabase/supabase.dart';

import 'legacy_migration_core.dart';
import 'legacy_migration_guards.dart';
import 'legacy_tenant_reset_core.dart';

const _defaultEnvironment = '.env.migration';

Future<void> main(List<String> arguments) async {
  SupabaseClient? client;
  try {
    final options = _CliOptions.parse(arguments);
    final environment = await _readEnvironment(options.environmentPath);
    final supabaseUrl = _requiredEnvironment(environment, 'SUPABASE_URL');
    final serviceRoleKey =
        _requiredEnvironment(environment, 'SUPABASE_SERVICE_ROLE_KEY');
    final projectRef = projectRefFromUrl(supabaseUrl);
    if (options.confirmProject != projectRef) {
      throw LegacyMigrationException(
        '--confirm-project deve ser igual ao projeto do ambiente ($projectRef).',
      );
    }
    stdout.writeln('Projeto: $projectRef');
    client = SupabaseClient(supabaseUrl, serviceRoleKey);
    final counts = await resetLegacyTenant(
      gateway: _SupabaseResetGateway(client),
      projectRef: projectRef,
      empresaId: options.empresaId,
    );
    for (final entry in counts.entries) {
      stdout.writeln('${entry.key}: ${entry.value} removidos');
    }
    stdout.writeln('Reset concluído.');
  } on LegacyMigrationException catch (error) {
    stderr.writeln('Reset não executado: ${error.message}');
    exitCode = 2;
  } on FileSystemException catch (error) {
    stderr.writeln('Não foi possível acessar o arquivo de ambiente: '
        '${error.message}');
    exitCode = 2;
  } on FormatException {
    stderr.writeln('O arquivo de ambiente possui formato inválido.');
    exitCode = 2;
  } catch (error) {
    stderr.writeln('O reset foi interrompido. Consulte o erro do Supabase.');
    stderr.writeln(error.runtimeType);
    exitCode = 1;
  } finally {
    await client?.dispose();
    exit(exitCode);
  }
}

class _SupabaseResetGateway implements LegacyTenantResetGateway {
  _SupabaseResetGateway(this._client);
  final SupabaseClient _client;

  @override
  Future<int> deleteByEmpresa(String table, String empresaId) async {
    final rows =
        await _client.from(table).delete().eq('empresa_id', empresaId).select(
              'id',
            );
    return rows.length;
  }
}

class _CliOptions {
  _CliOptions({
    required this.empresaId,
    required this.environmentPath,
    required this.confirmProject,
  });

  final String empresaId;
  final String environmentPath;
  final String confirmProject;

  static _CliOptions parse(List<String> arguments) {
    String? empresaId;
    var environmentPath = _defaultEnvironment;
    String? confirmProject;
    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      switch (argument) {
        case '--empresa-id':
          empresaId = _nextValue(arguments, ++index, '--empresa-id');
          break;
        case '--env':
          environmentPath = _nextValue(arguments, ++index, '--env');
          break;
        case '--confirm-project':
          confirmProject = _nextValue(arguments, ++index, '--confirm-project');
          break;
        case '--help':
        case '-h':
          _printUsage();
          exit(0);
        default:
          if (argument.startsWith('--empresa-id=')) {
            empresaId = argument.substring('--empresa-id='.length);
          } else if (argument.startsWith('--env=')) {
            environmentPath = argument.substring('--env='.length);
          } else if (argument.startsWith('--confirm-project=')) {
            confirmProject = argument.substring('--confirm-project='.length);
          } else {
            throw LegacyMigrationException(
                'Argumento não reconhecido. Use --help.');
          }
      }
    }
    if (empresaId == null || !_isUuid(empresaId)) {
      throw LegacyMigrationException('Informe um UUID válido em --empresa-id.');
    }
    if (confirmProject == null || confirmProject.isEmpty) {
      throw LegacyMigrationException('Informe o projeto em --confirm-project.');
    }
    return _CliOptions(
      empresaId: empresaId,
      environmentPath: environmentPath,
      confirmProject: confirmProject,
    );
  }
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
        'A variável $key é obrigatória no arquivo de ambiente.');
  }
  return value;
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
  stdout.writeln('Uso: dart run tool/reset_legacy_tenant.dart '
      '--empresa-id <UUID> --confirm-project <ref> [--env <arquivo>]');
  stdout.writeln('Apaga os dados migrados de uma empresa. Permitido apenas '
      'no Supabase local ou no projeto Dev.');
}
