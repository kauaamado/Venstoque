import 'formatters.dart';

/// Monta a mensagem de cobrança de uma parcela enviada pelo WhatsApp.
///
/// Quando [storeName] está vazio, a apresentação da loja é omitida.
String buildCollectionMessage({
  required String customerName,
  required int installmentNumber,
  required double value,
  required DateTime dueDate,
  String? storeName,
}) {
  final name = customerName.trim().isEmpty ? 'Cliente' : customerName.trim();
  final store = storeName?.trim() ?? '';
  final introduction = store.isEmpty
      ? 'Passando para lembrar'
      : 'Aqui é da *$store*. Passando para lembrar';

  return 'Olá, *$name*! 👋\n\n'
      '$introduction da parcela $installmentNumber no valor de '
      '*${AppFormatters.formatCurrency(value)}*, com vencimento em '
      '*${AppFormatters.formatDate(dueDate)}*.\n\n'
      'Pode nos informar quando consegue regularizar? '
      'Qualquer dúvida, é só responder aqui.';
}
