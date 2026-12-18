class ProdutoModel {
  const ProdutoModel({
    this.localId,
    this.id,
    required this.nome,
    required this.categoria,
    required this.fornecedor,
    this.cor,
    required this.precoCusto,
    required this.valorVenda,
    required this.quantidadeEstoque,
    this.ativo = true,
    this.imagemUrl,
    this.fotos = const [],
    this.descricao,
    this.anunciadoFb = false,
    this.anunciadoOlx = false,
  });

  final String? localId;
  final String? id;
  final String nome;
  final String categoria;
  final String fornecedor;
  final String? cor;
  final double precoCusto;
  final double valorVenda;
  final int quantidadeEstoque;
  final bool ativo;
  final String? imagemUrl;
  final List<String> fotos;
  final String? descricao;
  final bool anunciadoFb;
  final bool anunciadoOlx;

  bool get isLowStock => quantidadeEstoque <= 3;

  factory ProdutoModel.fromMap(Map<String, dynamic> map) {
    final rawFotos = map['fotos'];
    final fotosList = rawFotos is List
        ? rawFotos.map((e) => e.toString()).toList()
        : const <String>[];

    return ProdutoModel(
      localId: map['local_id']?.toString(),
      id: map['id']?.toString(),
      nome: map['nome']?.toString() ?? '',
      categoria: map['categoria']?.toString() ?? '',
      fornecedor: map['fornecedor']?.toString() ?? '',
      cor: map['cor']?.toString(),
      precoCusto: (map['preco_custo'] as num?)?.toDouble() ?? 0,
      valorVenda: (map['valor_venda'] as num?)?.toDouble() ?? 0,
      quantidadeEstoque: (map['quantidade_estoque'] as num?)?.toInt() ?? 0,
      ativo: map['ativo'] as bool? ?? true,
      imagemUrl: map['imagem_url']?.toString(),
      fotos: fotosList,
      descricao: map['descricao']?.toString(),
      anunciadoFb: map['anunciado_fb'] as bool? ?? false,
      anunciadoOlx: map['anunciado_olx'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'categoria': categoria,
      'fornecedor': fornecedor,
      if (cor != null) 'cor': cor,
      'preco_custo': precoCusto,
      'valor_venda': valorVenda,
      'quantidade_estoque': quantidadeEstoque,
      'ativo': ativo,
      if (imagemUrl != null) 'imagem_url': imagemUrl,
      if (fotos.isNotEmpty) 'fotos': fotos,
      if (descricao != null) 'descricao': descricao,
      'anunciado_fb': anunciadoFb,
      'anunciado_olx': anunciadoOlx,
    };
  }
}
