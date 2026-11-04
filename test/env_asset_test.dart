import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// O `.env` é empacotado no APK como asset: qualquer valor nele é público.
void main() {
  test('o .env empacotado só contém as chaves públicas do app', () {
    final file = File('.env');
    if (!file.existsSync()) return;

    const allowed = {'SUPABASE_URL', 'SUPABASE_ANON_KEY'};
    for (final raw in file.readAsLinesSync()) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final key = line.split('=').first.replaceFirst('#', '').trim();
      expect(
        line.startsWith('#') && line.contains('='),
        isFalse,
        reason: 'Linha comentada com valor no .env ($key): comentário também '
            'vai para o APK.',
      );
      if (line.startsWith('#')) continue;
      expect(
        allowed.contains(key),
        isTrue,
        reason: 'Chave $key não pode ficar no .env empacotado.',
      );
    }
  });
}
