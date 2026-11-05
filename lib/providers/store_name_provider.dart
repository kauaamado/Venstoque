/// Entrega o nome fantasia da empresa atual, mantendo o valor em memória.
class StoreNameProvider {
  StoreNameProvider(this._fetcher);

  final Future<String?> Function() _fetcher;
  String? _cached;

  /// Devolve `null` quando o nome não pôde ser obtido (por exemplo, sem
  /// conexão); nesse caso a próxima chamada tenta novamente.
  Future<String?> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    try {
      final name = (await _fetcher())?.trim();
      if (name == null || name.isEmpty) return null;
      return _cached = name;
    } catch (_) {
      return null;
    }
  }
}
