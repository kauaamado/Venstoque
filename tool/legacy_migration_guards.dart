import 'dart:io';

import 'package:crypto/crypto.dart';

import 'legacy_migration_core.dart';

/// Extrai o identificador do projeto Supabase a partir da URL do ambiente.
String projectRefFromUrl(String supabaseUrl) {
  final host = Uri.tryParse(supabaseUrl.trim())?.host.toLowerCase() ?? '';
  if (host == '127.0.0.1' || host == 'localhost') return 'local';
  const suffix = '.supabase.co';
  if (host.endsWith(suffix) && host.length > suffix.length) {
    final ref = host.substring(0, host.length - suffix.length);
    if (!ref.contains('.')) return ref;
  }
  throw LegacyMigrationException(
    'SUPABASE_URL não identifica um projeto Supabase.',
  );
}

/// SHA-256 em hexadecimal minúsculo dos bytes do arquivo.
Future<String> sha256OfFile(String path) async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
}

/// Exige confirmação explícita do projeto e do arquivo antes de gravar.
void assertApplyGuards({
  required String actualRef,
  required String? confirmedRef,
  required String actualSha256,
  required String? confirmedSha256,
}) {
  if (confirmedRef == null || confirmedRef.isEmpty) {
    throw LegacyMigrationException('--apply exige --confirm-project <ref>.');
  }
  if (confirmedRef != actualRef) {
    throw LegacyMigrationException(
      'O projeto do ambiente ($actualRef) não coincide com --confirm-project.',
    );
  }
  if (confirmedSha256 == null || confirmedSha256.isEmpty) {
    throw LegacyMigrationException('--apply exige --confirm-sha256 <hash>.');
  }
  if (confirmedSha256.toLowerCase() != actualSha256) {
    throw LegacyMigrationException(
      'O SHA-256 do arquivo de entrada não coincide com --confirm-sha256.',
    );
  }
}
