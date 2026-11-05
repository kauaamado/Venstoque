import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:venstoque/providers/store_name_provider.dart';
import 'package:venstoque/utils/collection_message.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('buildCollectionMessage', () {
    test('inclui loja, cliente, parcela, valor e vencimento', () {
      final message = buildCollectionMessage(
        customerName: 'Maria',
        installmentNumber: 2,
        value: 150,
        dueDate: DateTime(2026, 11, 10),
        storeName: 'Loja Exemplo',
      );

      expect(message, startsWith('Olá, *Maria*! 👋'));
      expect(message, contains('Aqui é da *Loja Exemplo*.'));
      expect(message, contains('parcela 2'));
      expect(message, contains('150,00'));
      expect(message, contains('*10/11/2026*'));
      expect(
        message,
        endsWith(
          'Pode nos informar quando consegue regularizar? '
          'Qualquer dúvida, é só responder aqui.',
        ),
      );
    });

    test('omite a apresentação quando não há nome da loja', () {
      final message = buildCollectionMessage(
        customerName: ' ',
        installmentNumber: 1,
        value: 10,
        dueDate: DateTime(2026, 11, 10),
        storeName: '  ',
      );

      expect(message, startsWith('Olá, *Cliente*!'));
      expect(message, isNot(contains('Aqui é da')));
      expect(message, contains('Passando para lembrar da parcela 1'));
    });
  });

  group('StoreNameProvider', () {
    test('guarda o nome em memória após a primeira leitura', () async {
      var calls = 0;
      final provider = StoreNameProvider(() async {
        calls++;
        return ' Loja Exemplo ';
      });

      expect(await provider.load(), 'Loja Exemplo');
      expect(await provider.load(), 'Loja Exemplo');
      expect(calls, 1);
    });

    test('devolve null em caso de falha e tenta de novo depois', () async {
      var fail = true;
      final provider = StoreNameProvider(() async {
        if (fail) throw Exception('sem rede');
        return 'Loja Exemplo';
      });

      expect(await provider.load(), isNull);
      fail = false;
      expect(await provider.load(), 'Loja Exemplo');
    });
  });
}
