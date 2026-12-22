class ProdutoModel {
  const ProdutoModel({
    this.localId,
    this.id,
    required this.nome,
    required this.categoria,
    required this.fornecedor,
    this.cor,
    this.modelo,
    this.atributos = const {},
    this.sku,
    this.codigoBarras,
    this.produtoPaiId,
    this.slug,
    required this.precoCusto,
    required this.valorVenda,
    this.precoAvista,
    this.precoPromocional,
    this.promocaoAte,
    required this.quantidadeEstoque,
    this.estoqueMinimo = 0,
    this.estoqueReservado = 0,
    this.estoqueEncomendado = 0,
    this.previsaoEntregaEm,
    this.ativo = true,
    this.imagemUrl,
    this.fotos = const [],
    this.descricao,
    this.anunciadoFb = false,
    this.anunciadoOlx = false,
    this.anunciadoFbEm,
    this.anunciadoOlxEm,
    this.excluidoEm,
  });

  final String? localId;
  final String? id;
  final String nome;
  final String categoria;
  final String fornecedor;
  final String? cor;
  final String? modelo;
  final Map<String, String> atributos;
  final String? sku;
  final String? codigoBarras;
  final String? produtoPaiId;
  final String? slug;
  final double precoCusto;
  final double valorVenda;
  final double? precoAvista;
  final double? precoPromocional;
  final DateTime? promocaoAte;
  final int quantidadeEstoque;
  final int estoqueMinimo;
  final int estoqueReservado;
  final int estoqueEncomendado;
  final DateTime? previsaoEntregaEm;
  final bool ativo;
  final String? imagemUrl;
  final List<String> fotos;
  final String? descricao;
  final bool anunciadoFb;
  final bool anunciadoOlx;
  final DateTime? anunciadoFbEm;
  final DateTime? anunciadoOlxEm;
  final DateTime? excluidoEm;

  bool get isLowStock => estoqueMinimo > 0
      ? quantidadeEstoque <= estoqueMinimo
      : quantidadeEstoque <= 3;

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    final text = raw.toString().trim();
    return text.isEmpty ? null : DateTime.tryParse(text);
  }

  static Map<String, String> parseAttributes(dynamic raw) {
    if (raw is! Map) return const {};
    final parsed = <String, String>{};
    raw.forEach((key, value) {
      final k = key?.toString().trim() ?? '';
      final v = value?.toString().trim() ?? '';
      if (k.isNotEmpty && v.isNotEmpty) {
        parsed[k] = v;
      }
    });
    return Map<String, String>.unmodifiable(parsed);
  }

  factory ProdutoModel.fromMap(Map<String, dynamic> map) {
    final rawFotos = map['fotos'];
    final fotosList = rawFotos is List
        ? rawFotos.map((e) => e.toString()).toList()
        : const <String>[];
    final atributosMap = parseAttributes(map['atributos']);

    return ProdutoModel(
      localId: map['local_id']?.toString(),
      id: map['id']?.toString(),
      nome: map['nome']?.toString() ?? '',
      categoria: map['categoria']?.toString() ?? '',
      fornecedor: map['fornecedor']?.toString() ?? '',
      cor: map['cor']?.toString(),
      modelo: map['modelo']?.toString(),
      atributos: atributosMap,
      sku: map['sku']?.toString(),
      codigoBarras: map['codigo_barras']?.toString(),
      produtoPaiId: map['produto_pai_id']?.toString(),
      slug: map['slug']?.toString(),
      precoCusto: (map['preco_custo'] as num?)?.toDouble() ?? 0,
      valorVenda: (map['valor_venda'] as num?)?.toDouble() ?? 0,
      precoAvista: (map['preco_avista'] as num?)?.toDouble(),
      precoPromocional: (map['preco_promocional'] as num?)?.toDouble(),
      promocaoAte: _parseDate(map['promocao_ate']),
      quantidadeEstoque: (map['quantidade_estoque'] as num?)?.toInt() ?? 0,
      estoqueMinimo: (map['estoque_minimo'] as num?)?.toInt() ?? 0,
      estoqueReservado: (map['estoque_reservado'] as num?)?.toInt() ?? 0,
      estoqueEncomendado: (map['estoque_encomendado'] as num?)?.toInt() ?? 0,
      previsaoEntregaEm: _parseDate(map['previsao_entrega_em']),
      ativo: map['ativo'] as bool? ?? true,
      imagemUrl: map['imagem_url']?.toString(),
      fotos: fotosList,
      descricao: map['descricao']?.toString(),
      anunciadoFb: map['anunciado_fb'] as bool? ?? false,
      anunciadoOlx: map['anunciado_olx'] as bool? ?? false,
      anunciadoFbEm: _parseDate(map['anunciado_fb_em']),
      anunciadoOlxEm: _parseDate(map['anunciado_olx_em']),
      excluidoEm: _parseDate(map['excluido_em']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'categoria': categoria,
      'fornecedor': fornecedor,
      if (cor != null) 'cor': cor,
      if (modelo != null) 'modelo': modelo,
      if (atributos.isNotEmpty) 'atributos': atributos,
      if (sku != null) 'sku': sku,
      if (codigoBarras != null) 'codigo_barras': codigoBarras,
      if (produtoPaiId != null) 'produto_pai_id': produtoPaiId,
      if (slug != null) 'slug': slug,
      'preco_custo': precoCusto,
      'valor_venda': valorVenda,
      if (precoAvista != null) 'preco_avista': precoAvista,
      if (precoPromocional != null) 'preco_promocional': precoPromocional,
      if (promocaoAte != null) 'promocao_ate': promocaoAte!.toIso8601String(),
      'quantidade_estoque': quantidadeEstoque,
      'estoque_minimo': estoqueMinimo,
      'estoque_reservado': estoqueReservado,
      'estoque_encomendado': estoqueEncomendado,
      if (previsaoEntregaEm != null)
        'previsao_entrega_em': previsaoEntregaEm!.toIso8601String(),
      'ativo': ativo,
      if (imagemUrl != null) 'imagem_url': imagemUrl,
      if (fotos.isNotEmpty) 'fotos': fotos,
      if (descricao != null) 'descricao': descricao,
      'anunciado_fb': anunciadoFb,
      'anunciado_olx': anunciadoOlx,
      if (anunciadoFbEm != null)
        'anunciado_fb_em': anunciadoFbEm!.toIso8601String(),
      if (anunciadoOlxEm != null)
        'anunciado_olx_em': anunciadoOlxEm!.toIso8601String(),
      if (excluidoEm != null) 'excluido_em': excluidoEm!.toIso8601String(),
    };
  }
}
