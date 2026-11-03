import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/legacy_migration_core.dart';
import '../tool/legacy_migration_guards.dart';

void main() {
  group('projectRefFromUrl', () {
    test('extrai o ref de um projeto hospedado', () {
      expect(
        projectRefFromUrl('https://abcdefghijklmnopqrst.supabase.co'),
        'abcdefghijklmnopqrst',
      );
    });

    test('reconhece ambiente local', () {
      expect(projectRefFromUrl('http://127.0.0.1:54321'), 'local');
      expect(projectRefFromUrl('http://localhost:54321'), 'local');
    });

    test('rejeita outros formatos', () {
      expect(
        () => projectRefFromUrl('https://exemplo.com'),
        throwsA(isA<LegacyMigrationException>()),
      );
    });
  });

  test('sha256OfFile calcula o hash em hexadecimal minúsculo', () async {
    final dir = Directory.systemTemp.createTempSync('guards_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/entrada.txt')..writeAsStringSync('abc');
    expect(
      await sha256OfFile(file.path),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
  });

  group('assertApplyGuards', () {
    void call({
      String actualRef = 'ref',
      String? confirmedRef = 'ref',
      String actualSha = 'hash',
      String? confirmedSha = 'hash',
    }) =>
        assertApplyGuards(
          actualRef: actualRef,
          confirmedRef: confirmedRef,
          actualSha256: actualSha,
          confirmedSha256: confirmedSha,
        );

    Matcher failsWith(String message) => throwsA(
          isA<LegacyMigrationException>()
              .having((e) => e.message, 'message', message),
        );

    test('exige --confirm-project', () {
      expect(() => call(confirmedRef: null),
          failsWith('--apply exige --confirm-project <ref>.'));
    });

    test('rejeita projeto divergente', () {
      expect(
        () => call(confirmedRef: 'outro'),
        failsWith('O projeto do ambiente (ref) não coincide com '
            '--confirm-project.'),
      );
    });

    test('exige --confirm-sha256', () {
      expect(() => call(confirmedSha: null),
          failsWith('--apply exige --confirm-sha256 <hash>.'));
    });

    test('rejeita hash divergente', () {
      expect(
        () => call(confirmedSha: 'x'),
        failsWith('O SHA-256 do arquivo de entrada não coincide com '
            '--confirm-sha256.'),
      );
    });

    test('aceita quando tudo coincide', () {
      expect(call, returnsNormally);
    });
  });
}
