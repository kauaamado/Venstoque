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
  double precoCusto = 0;
  double valorVenda = 0;
  int quantidadeEstoque = 0;
  bool ativo = true;
  String? imagemUrl;
  List<String> fotos = [];
  String? descricao;
  bool anunciadoFb = false;
  bool anunciadoOlx = false;
  bool syncPending = false;
  bool pendingDelete = false;
  int syncRevision = 0;
}
