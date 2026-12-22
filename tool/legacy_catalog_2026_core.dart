enum CatalogPriorityGroup {
  garrafas(0, 'Garrafas'),
  copos(1, 'Copos e Cuias'),
  relogios(2, 'Relógios'),
  outros(3, 'Outros');

  const CatalogPriorityGroup(this.order, this.label);
  final int order;
  final String label;
}

class CuratedProductCandidate {
  const CuratedProductCandidate({
    required this.nome,
    required this.nomeExibicao,
    required this.categoria,
    required this.grupo,
    required this.cor,
    required this.modelo,
    required this.atributos,
    required this.descricao,
    required this.valorVendaCentavos,
    required this.ocorrencias,
    required this.exemplosOriginais,
    required this.requerRevisao,
    this.motivoRevisao,
  });

  final String nome;
  final String nomeExibicao;
  final String categoria;
  final CatalogPriorityGroup grupo;
  final String? cor;
  final String? modelo;
  final Map<String, String> atributos;
  final String? descricao;
  final int valorVendaCentavos;
  final int ocorrencias;
  final List<String> exemplosOriginais;
  final bool requerRevisao;
  final String? motivoRevisao;
}

final int _jan2026UtcMillis =
    DateTime.utc(2026, 1, 1, 3).millisecondsSinceEpoch;

final RegExp _noiseStartRe = RegExp(
  r'^(entrada|pagamento|pagamentos|primeira|restante|chave\s*pix|pix|garantia|obrigado|obrigada|obs\b|observa|parc(?:ela)?s?\b|\d+\s*[xX×]|\d{1,2}/\d{1,2}|/\d{1,2}|décimo|decimo|13º|pago\b|à\s*vista|a\s*vista|avista|troco|desconto|total\b|junto\s+com|devolv|ficou|falta|valor\b|frete|entrega\b|r?\$|todo\s+dia\b|data\b|cliente\b|paga\b)',
  caseSensitive: false,
);

final RegExp _onlyNumbersOrPunctRe = RegExp(r'^[\d\s.,/R$×xX\-–+:=()]+$');

final RegExp _qtyPrefixSpacedRe = RegExp(
  r'^\s*0*(\d{1,2})\s*(?:un(?:id(?:ade)?s?)?|pçs?|pcs?|par(?:es)?|x\b)?\s+',
  caseSensitive: false,
);
final RegExp _qtyPrefixGluedRe = RegExp(
  r'^\s*0(\d)(?=[a-zA-ZÀ-ÿ])',
  caseSensitive: false,
);

final RegExp _priceSuffixRe = RegExp(
  r'\s*(?:[-–•:]\s*)?(?:(?:R?\$\s*\d{1,4}(?:\.\d{3})*(?:[.,]\d{1,2})?)|(?:\d{1,4}(?:\.\d{3})*,\d{2}))(?:\s*(?:pago|ok))?\s*$',
  caseSensitive: false,
);
final RegExp _inlinePriceRe = RegExp(
  r'R?\$\s*(\d{1,4}(?:\.\d{3})*(?:,\d{1,2})?)',
  caseSensitive: false,
);
final RegExp _ambiguousSpaceMlRe =
    RegExp(r'\b\d+\s+\d{3}\s*ml\b', caseSensitive: false);
final RegExp _capacityRe = RegExp(
  r'\b(\d+(?:[.,]\d+)?\s*(?:ml|l|lt|litros?|gb|w|mah))\b',
  caseSensitive: false,
);

const Set<String> _genericIgnoredKeys = {
  'perfume',
  'perfumes',
  'decante',
  'decantes',
  'hidratante',
  'hidratantes',
  'body splash',
  'maquiagem',
  'garantia',
  'assinatura',
  'entrega',
  'frete',
  'troca',
  'data',
  'todo',
  'dia',
  'na',
  'paga',
  'cliente',
  'de',
  'brinde',
  'conjunto',
  'kit',
};

const Map<String, String> _colorVocabulary = {
  'preto': 'Preto',
  'preta': 'Preta',
  'branco': 'Branco',
  'branca': 'Branca',
  'azul': 'Azul',
  'rosa': 'Rosa',
  'rose': 'Rosé',
  'vermelho': 'Vermelho',
  'vermelha': 'Vermelha',
  'verde': 'Verde',
  'amarelo': 'Amarelo',
  'amarela': 'Amarela',
  'roxo': 'Roxo',
  'roxa': 'Roxa',
  'lilas': 'Lilás',
  'cinza': 'Cinza',
  'prata': 'Prata',
  'dourado': 'Dourado',
  'dourada': 'Dourada',
  'marrom': 'Marrom',
  'bege': 'Bege',
  'laranja': 'Laranja',
};

const Map<String, String> _printOrTeamVocabulary = {
  'vasco': 'Vasco',
  'flamengo': 'Flamengo',
  'botafogo': 'Botafogo',
  'fluminense': 'Fluminense',
  'brasil': 'Brasil',
  'portugal': 'Portugal',
  'stitch': 'Stitch',
  'naruto': 'Naruto',
  'frozen': 'Frozen',
  'floral': 'Floral',
  'flor': 'Flor',
  'farm': 'Farm',
  'abacaxi e uva': 'Abacaxi e Uva',
  'araras': 'Araras',
};

const Map<String, String> _brandVocabulary = {
  'stanley': 'Stanley',
  'casio': 'Casio',
  'g-shock': 'G-Shock',
  'a gold': 'Alpha Gold',
  'alpha gold': 'Alpha Gold',
  'iphone': 'Apple',
  'poco': 'Xiaomi Poco',
  'lattafa': 'Lattafa',
};

const Map<String, String> _modelVocabulary = {
  'stanley': 'Stanley',
  's11 pro': 'S11 Pro',
  '11 pro': '11 Pro',
  's11': 'S11',
  'g-shock': 'G-Shock',
  'casio': 'Casio',
  'a gold': 'Alpha Gold',
  'alpha gold': 'Alpha Gold',
  'iphone 16 pro max': 'iPhone 16 Pro Max',
  'iphone 15 pro': 'iPhone 15 Pro',
  'iphone 15': 'iPhone 15',
  'iphone 13': 'iPhone 13',
  'poco c85': 'Poco C85',
  'c85': 'C85',
  '15c': '15C',
};

const Map<String, String> _typoReplacements = {
  'smartch watch': 'smartwatch',
  'relogio smartch watch': 'smartwatch',
  'relogio smatch': 'smartwatch',
  'smatch watch': 'smartwatch',
  'smart watch': 'smartwatch',
  'smartch': 'smartwatch',
  'tolhas': 'toalha',
  'toalhas': 'toalha',
  'cassio': 'casio',
  'gshok': 'g-shock',
  'g shok': 'g-shock',
  'parfam': 'parfum',
  'infatil': 'infantil',
  'infantis': 'infantil',
  'stchi': 'stitch',
  'farme': 'farm',
  'garrafas termicas': 'garrafa termica',
  'garrafa termicas': 'garrafa termica',
  'garrafas': 'garrafa',
  'copos termicos': 'copo termico',
  'copos': 'copo',
  'cuias': 'cuia',
  'canecas': 'caneca',
  'kit meias': 'kit meia',
  'bolsas termicas': 'bolsa termica',
  'bolsas': 'bolsa',
  'calcas': 'calca',
  'pergume': 'perfume',
  'perfurme': 'perfume',
  'clud de nuit': 'club de nuit',
  'khamara': 'khamrah',
  'amarantti': 'amerratti',
  'ameratti': 'amerratti',
  'sabha': 'sabah',
  'ourd for glory': 'oud for glory',
  'relogios': 'relogio',
  'escovas eletricas': 'escova eletrica',
  'escovas': 'escova',
  'portatil': 'portatil',
  'portateis': 'portatil',
  'recarregavel': 'recarregavel',
  'lampada': 'lampada',
  'elastano': 'elastano',
  'poliste': 'poliester',
  'poliester': 'poliester',
  'tarca': 'taca',
  'agold': 'alpha gold',
  'promax': 'pro max',
};

const Set<String> _perfumeAliasTokens = {
  'perfume',
  'asad',
  'yara',
  'khamrah',
  'club',
  'nuit',
  'fakhar',
  'sabah',
  'salvo',
  'amerratti',
  'kingdom',
  'pisa',
  'lionheart',
  'vanilla',
  'voyage',
  'oud',
  'glory',
  'philos',
  'mandarim',
  'intrude',
  'milena',
  'athena',
  'dalal',
  'yum',
  '212',
  'lattafa',
  'royal',
  'the',
  'elixir',
  '9pm',
};

const Set<String> _perfumeGenericModifiers = {
  'perfume',
  'parfum',
  'eau',
  'de',
  'for',
  'black',
  'rosa',
  'vermelho',
  'amarelo',
  'branco',
  'azul',
  'gold',
  'silver',
  'intense',
  'elixir',
  'bourbon',
  'urban',
};

String stripDiacritics(String input) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ';
  const to = 'aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN';
  final buffer = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    final idx = from.indexOf(ch);
    buffer.write(idx >= 0 ? to[idx] : ch);
  }
  return buffer.toString();
}

String normalizeProductKey(String raw) {
  var text = stripDiacritics(raw.toLowerCase())
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  text = text.replaceAllMapped(
    RegExp(r'\b(1\.100|1\.200|800|600|450|420|350|320)\b(?!\s*ml)'),
    (m) => '${m.group(1)}ml',
  );

  final keys = _typoReplacements.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final k in keys) {
    text = text.replaceAll(
      RegExp('\\b${RegExp.escape(k)}\\b'),
      _typoReplacements[k]!,
    );
  }

  text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return text;
}

String _stripPerfumePrefix(String normalized) {
  return normalized.replaceFirst(RegExp(r'^perfume\s+'), '').trim();
}

bool _matchesExistingActiveProduct(
  String normalized,
  Set<String> existingStripped,
  List<Set<String>> existingTokenSets,
) {
  final stripped = _stripPerfumePrefix(normalized);
  if (existingStripped.contains(normalized) ||
      existingStripped.contains(stripped)) {
    return true;
  }

  final tokens = stripped
      .split(' ')
      .where((t) => t.length >= 2 && !_perfumeGenericModifiers.contains(t))
      .toSet();
  if (tokens.isEmpty) return false;

  final looksLikePerfume = normalized.startsWith('perfume ') ||
      tokens.any(_perfumeAliasTokens.contains);
  if (!looksLikePerfume) return false;

  for (final activeTokens in existingTokenSets) {
    if (tokens.every(activeTokens.contains)) {
      return true;
    }
  }
  return false;
}

int? _tryParseMoneyCents(String raw) {
  var clean = raw.trim();
  if (clean.contains(',')) {
    clean = clean.replaceAll('.', '').replaceAll(',', '.');
  } else if (clean.contains('.')) {
    final parts = clean.split('.');
    if (parts.last.length == 3) {
      clean = clean.replaceAll('.', '');
    }
  }
  final parsed = double.tryParse(clean);
  if (parsed == null || parsed <= 0) return null;
  return (parsed * 100).round();
}

CatalogPriorityGroup _classifyGroup(String key) {
  if (key.contains('garrafa') || key.contains('squeeze')) {
    return CatalogPriorityGroup.garrafas;
  }
  if (key.contains('copo') ||
      key.contains('cuia') ||
      key.contains('caneca') ||
      key.contains('taca')) {
    return CatalogPriorityGroup.copos;
  }
  if (key.contains('relogio') ||
      key.contains('smartwatch') ||
      key.contains('g-shock') ||
      key.contains('casio') ||
      key.contains('apple watch')) {
    return CatalogPriorityGroup.relogios;
  }
  return CatalogPriorityGroup.outros;
}

String _suggestCategory(CatalogPriorityGroup group, String key) {
  switch (group) {
    case CatalogPriorityGroup.garrafas:
      return 'Garrafas';
    case CatalogPriorityGroup.copos:
      return 'Copos e Cuias';
    case CatalogPriorityGroup.relogios:
      return 'Relógios';
    case CatalogPriorityGroup.outros:
      if (key.contains('calca') ||
          key.contains('short') ||
          key.contains('camisa') ||
          key.contains('casaco') ||
          key.contains('blusa') ||
          key.contains('bermuda') ||
          key.contains('vestido') ||
          key.contains('saia') ||
          key.contains('meia') ||
          key.contains('cueca') ||
          key.contains('sutia') ||
          key.contains('cinto') ||
          key.contains('bone') ||
          key.contains('touca') ||
          key.contains('chapeu')) {
        return 'Roupas';
      }
      if (key.contains('camera') ||
          key.contains('fone') ||
          key.contains('carregador') ||
          key.contains('caixa de som') ||
          key.contains('caixinha de som') ||
          key.contains('projetor') ||
          key.contains('iphone') ||
          key.contains('celular') ||
          key.contains('telefone') ||
          key.contains('poco') ||
          key.contains('iptv') ||
          key.contains('tv stick') ||
          key.contains('ventilador') ||
          key.contains('aspirador') ||
          key.contains('cabo') ||
          key.contains('fonte') ||
          key.contains('adaptador') ||
          key.contains('pendrive')) {
        return 'Eletrônicos';
      }
      if (key.contains('toalha') ||
          key.contains('lampada') ||
          key.contains('espelho') ||
          key.contains('tapete') ||
          key.contains('lencol') ||
          key.contains('travesseiro')) {
        return 'Casa e Banho';
      }
      if (key.contains('barbear') ||
          key.contains('barbeador') ||
          key.contains('escova eletrica') ||
          key.contains('desodorante') ||
          key.contains('pasta') ||
          key.contains('aparador') ||
          key.contains('shampoo')) {
        return 'Barbearia e Higiene';
      }
      if (key.contains('bolsa') ||
          key.contains('mochila') ||
          key.contains('carteira')) {
        return 'Bolsas e Acessórios';
      }
      if (key.contains('maquiagem') ||
          key.contains('maleta') ||
          key.contains('body splash') ||
          key.contains('hidratante')) {
        return 'Beleza e Cosméticos';
      }
      if (key.startsWith('perfume ') ||
          key.split(' ').any(_perfumeAliasTokens.contains)) {
        return 'Perfumes';
      }
      return 'Diversos';
  }
}

String _toDisplayWord(String word, {bool isFirst = false}) {
  const specialWords = {
    'ml': 'ml',
    'l': 'L',
    'gb': 'GB',
    'iptv': 'IPTV',
    '4k': '4K',
    '5g': '5G',
    's11': 'S11',
    '15c': '15C',
    'c85': 'C85',
    'g-shock': 'G-Shock',
    'smartwatch': 'Smartwatch',
    'iphone': 'iPhone',
    'termica': 'Térmica',
    'termico': 'Térmico',
    'portatil': 'Portátil',
    'lampada': 'Lâmpada',
    'relogio': 'Relógio',
    'calca': 'Calça',
    'taca': 'Taça',
    'bone': 'Boné',
    'chapeu': 'Chapéu',
    'maquina': 'Máquina',
    'eletrica': 'Elétrica',
    'poliester': 'Poliéster',
    'recarregavel': 'Recarregável',
    'de': 'de',
    'e': 'e',
    'do': 'do',
    'da': 'da',
    'para': 'para',
    'com': 'com',
  };

  if (specialWords.containsKey(word)) {
    final mapped = specialWords[word]!;
    if (isFirst && (mapped == 'de' || mapped == 'e' || mapped == 'para')) {
      return mapped[0].toUpperCase() + mapped.substring(1);
    }
    return mapped;
  }
  if (RegExp(r'^\d+(?:[.,]\d+)?ml$').hasMatch(word)) {
    return word;
  }
  return word[0].toUpperCase() + word.substring(1);
}

String _toDisplayName(String normalizedKey) {
  final words = normalizedKey.split(' ').where((w) => w.isNotEmpty).toList();
  return [
    for (var i = 0; i < words.length; i++)
      _toDisplayWord(words[i], isFirst: i == 0),
  ].join(' ');
}

String? _extractFirstMatch(String normalized, Map<String, String> vocab) {
  final keys = vocab.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final k in keys) {
    if (RegExp('\\b${RegExp.escape(k)}\\b').hasMatch(normalized)) {
      return vocab[k];
    }
  }
  return null;
}

String _removeExtractedFromBaseName(
  String normalized,
  List<String?> valuesToStrip,
) {
  var base = normalized;
  for (final val in valuesToStrip) {
    if (val == null || val.isEmpty) continue;
    final normVal = stripDiacritics(val.toLowerCase());
    base = base.replaceAll(
      RegExp('\\b${RegExp.escape(normVal)}\\b'),
      ' ',
    );
  }
  base = base.replaceAll(RegExp(r'\s+'), ' ').trim();
  // Remove dangling connectors like "para", "de", "com" at edges.
  base = base.replaceAll(RegExp(r'\b(de|e|do|da|para|com)\s*$'), '').trim();
  return base.isEmpty ? normalized : base;
}

String formatDisplayName({
  required String baseName,
  required String? marca,
  required String? modelo,
  required String? cor,
  required Map<String, String> atributos,
}) {
  final parts = <String>[baseName.trim()];
  final seenLower = baseName.toLowerCase().split(' ').toSet();

  void addToken(String? raw) {
    if (raw == null) return;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    final words = trimmed.toLowerCase().split(' ');
    if (words.every(seenLower.contains)) return;
    parts.add(trimmed);
    seenLower.addAll(words);
  }

  addToken(marca);
  addToken(modelo);
  addToken(cor);
  addToken(atributos['capacidade']);
  addToken(atributos['tamanho']);
  addToken(atributos['estampa']);

  return parts.join(' ');
}

String? _buildDescription(Map<String, String> attrs) {
  final parts = <String>[
    if (attrs['capacidade'] != null) 'Capacidade: ${attrs['capacidade']}',
    if (attrs['tamanho'] != null) 'Tamanho: ${attrs['tamanho']}',
    if (attrs['estampa'] != null) 'Estampa/Tema: ${attrs['estampa']}',
    if (attrs['marca'] != null) 'Marca: ${attrs['marca']}',
  ];
  return parts.isEmpty ? null : parts.join(' • ');
}

class _Accumulator {
  _Accumulator({
    required this.key,
    required this.baseName,
    required this.displayName,
    required this.grupo,
    required this.categoria,
    required this.cor,
    required this.modelo,
    required this.atributos,
    required this.descricao,
  });

  final String key;
  final String baseName;
  final String displayName;
  final CatalogPriorityGroup grupo;
  final String categoria;
  final String? cor;
  final String? modelo;
  final Map<String, String> atributos;
  final String? descricao;
  int ocorrencias = 0;
  int lastSaleMillis = 0;
  int lastPriceCents = 0;
  bool requerRevisao = false;
  String? motivoRevisao;
  final List<String> exemplos = [];
}

List<CuratedProductCandidate> extractCuratedCatalog2026({
  required List<Map<String, dynamic>> sales,
  required Set<String> existingActiveProductNamesNormalized,
}) {
  final existingStripped = <String>{
    for (final name in existingActiveProductNamesNormalized) ...[
      normalizeProductKey(name),
      _stripPerfumePrefix(normalizeProductKey(name)),
    ],
  };
  final existingTokenSets = <Set<String>>[
    for (final name in existingActiveProductNamesNormalized)
      normalizeProductKey(name).split(' ').where((t) => t.length >= 2).toSet(),
  ];

  final buckets = <String, _Accumulator>{};

  for (final sale in sales) {
    final saleMillis = (sale['z'] as num?)?.toInt() ?? 0;
    if (saleMillis < _jan2026UtcMillis) continue;

    final rawDesc = sale['y']?.toString() ?? '';
    if (rawDesc.trim().isEmpty) continue;
    final saleTotalCents =
        (((sale['w'] as num?)?.toDouble() ?? 0) * 100).round();

    final lines = rawDesc
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    for (final rawLine in lines) {
      final line = rawLine.replaceAll(RegExp(r'[.;,]+$'), '').trim();
      if (line.isEmpty || _noiseStartRe.hasMatch(line)) continue;
      if (_onlyNumbersOrPunctRe.hasMatch(line)) continue;

      var linePriceCents = 0;
      final inlineMatch = _inlinePriceRe.firstMatch(line);
      if (inlineMatch != null) {
        linePriceCents = _tryParseMoneyCents(inlineMatch.group(1)!) ?? 0;
      }

      var itemText = line;
      var qty = 1;
      final spacedQty = _qtyPrefixSpacedRe.firstMatch(itemText);
      if (spacedQty != null) {
        qty = int.tryParse(spacedQty.group(1)!) ?? 1;
        itemText = itemText.substring(spacedQty.end);
      } else {
        final gluedQty = _qtyPrefixGluedRe.firstMatch(itemText);
        if (gluedQty != null) {
          qty = int.tryParse(gluedQty.group(1)!) ?? 1;
          itemText = itemText.substring(gluedQty.end);
        }
      }

      final priceMatch = _priceSuffixRe.firstMatch(itemText);
      if (priceMatch != null) {
        if (linePriceCents == 0 && priceMatch.group(0) != null) {
          final inner = _inlinePriceRe.firstMatch(priceMatch.group(0)!);
          linePriceCents = _tryParseMoneyCents(
                inner?.group(1) ?? priceMatch.group(0)!,
              ) ??
              0;
        }
        itemText = itemText.substring(0, priceMatch.start);
      }

      itemText = itemText
          .replaceAll(
            RegExp(r'\bR?\$\s*\d+(?:[.,]\d+)?\b', caseSensitive: false),
            '',
          )
          .replaceAll(RegExp(r'\s+(?:pago|ok)\s*$', caseSensitive: false), '')
          .replaceAll(RegExp(r'[\s.,\-–:=]+$'), '')
          .trim();

      if (itemText.length < 3 || _onlyNumbersOrPunctRe.hasMatch(itemText)) {
        continue;
      }
      if (_noiseStartRe.hasMatch(itemText)) continue;

      final normalized = normalizeProductKey(itemText);
      if (_genericIgnoredKeys.contains(normalized)) continue;
      if (_matchesExistingActiveProduct(
        normalized,
        existingStripped,
        existingTokenSets,
      )) {
        continue;
      }

      final isAmbiguousMl = _ambiguousSpaceMlRe.hasMatch(itemText);
      final capMatch = _capacityRe.firstMatch(normalized);
      final capacidade = capMatch?.group(1);
      final cor = _extractFirstMatch(normalized, _colorVocabulary);
      final estampa = _extractFirstMatch(normalized, _printOrTeamVocabulary);
      final marca = _extractFirstMatch(normalized, _brandVocabulary);
      final modelo = _extractFirstMatch(normalized, _modelVocabulary);

      final atributos = <String, String>{
        if (marca != null) 'marca': marca,
        if (capacidade != null) 'capacidade': capacidade,
        if (estampa != null) 'estampa': estampa,
      };

      final grupo = _classifyGroup(normalized);
      final categoria = _suggestCategory(grupo, normalized);

      // Keep clean base name for Garrafas/Copos/Relógios/Roupas when attributes were extracted.
      final baseNormalized = _removeExtractedFromBaseName(
        normalized,
        [cor, marca, modelo, capacidade, estampa],
      );
      final baseDisplay = _toDisplayName(baseNormalized);
      final displayFull = formatDisplayName(
        baseName: baseDisplay,
        marca: marca,
        modelo: modelo,
        cor: cor,
        atributos: atributos,
      );

      final acc = buckets.putIfAbsent(
        normalized,
        () => _Accumulator(
          key: normalized,
          baseName: baseDisplay,
          displayName: displayFull,
          grupo: grupo,
          categoria: categoria,
          cor: cor,
          modelo: modelo,
          atributos: atributos,
          descricao: _buildDescription(atributos),
        ),
      );

      acc.ocorrencias += 1;
      if (isAmbiguousMl) {
        acc.requerRevisao = true;
        acc.motivoRevisao =
            'Medida com espaço na descrição original (confirmar se é quantidade + ml).';
      }

      final candidateUnitPrice = linePriceCents > 0
          ? (qty > 1 ? (linePriceCents / qty).round() : linePriceCents)
          : (lines.length == 1 && qty == 1 ? saleTotalCents : 0);

      if (candidateUnitPrice > 0 && saleMillis >= acc.lastSaleMillis) {
        acc.lastSaleMillis = saleMillis;
        acc.lastPriceCents = candidateUnitPrice;
      }

      if (acc.exemplos.length < 3 && !acc.exemplos.contains(rawLine)) {
        acc.exemplos.add(rawLine);
      }
    }
  }

  final candidates = buckets.values
      .map(
        (acc) => CuratedProductCandidate(
          nome: acc.baseName,
          nomeExibicao: acc.displayName,
          categoria: acc.categoria,
          grupo: acc.grupo,
          cor: acc.cor,
          modelo: acc.modelo,
          atributos: Map.unmodifiable(acc.atributos),
          descricao: acc.descricao,
          valorVendaCentavos: acc.lastPriceCents,
          ocorrencias: acc.ocorrencias,
          exemplosOriginais: List.unmodifiable(acc.exemplos),
          requerRevisao: acc.requerRevisao,
          motivoRevisao: acc.motivoRevisao,
        ),
      )
      .toList();

  candidates.sort((a, b) {
    final groupCmp = a.grupo.order.compareTo(b.grupo.order);
    if (groupCmp != 0) return groupCmp;
    final occCmp = b.ocorrencias.compareTo(a.ocorrencias);
    if (occCmp != 0) return occCmp;
    return a.nomeExibicao.compareTo(b.nomeExibicao);
  });

  return candidates;
}
