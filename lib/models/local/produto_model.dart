import 'package:isar_community/isar.dart';

part 'produto_model.g.dart';

@collection
class ProdutoLocal {
  Id id = Isar.autoIncrement;

  @Index()
  String? supabaseId;

  @Index()
  String? empresaId;

  @Index()
  int rowVersion = 0;

  int bootstrapGeneration = 0;

  String nome = '';
  String categoria = '';
  String fornecedor = '';
  String? cor;
  String? modelo;
  String? atributosJson;
  String? sku;
  String? codigoBarras;
  String? produtoPaiId;
  String? slug;
  double precoCusto = 0;
  double valorVenda = 0;
  double? precoAvista;
  double? precoPromocional;
  DateTime? promocaoAte;
  int quantidadeEstoque = 0;
  int estoqueMinimo = 0;
  int estoqueReservado = 0;
  int estoqueEncomendado = 0;
  DateTime? previsaoEntregaEm;
  bool ativo = true;
  String? imagemUrl;
  List<String> fotos = [];
  String? descricao;
  bool anunciadoFb = false;
  bool anunciadoOlx = false;
  DateTime? anunciadoFbEm;
  DateTime? anunciadoOlxEm;
  DateTime? excluidoEm;
  bool syncPending = false;
  bool pendingDelete = false;
  int syncRevision = 0;
}
