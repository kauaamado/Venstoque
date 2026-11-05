import 'package:isar_community/isar.dart';

part 'catalogo_model.g.dart';

/// Item de um catálogo da empresa (fornecedores ou categorias).
///
/// Os dois catálogos compartilham a mesma collection; `tipo` guarda o nome da
/// entidade de sync (`CatalogoTipo.entity`).
@collection
class CatalogoLocal {
  Id id = Isar.autoIncrement;

  @Index()
  String tipo = '';

  @Index()
  String? supabaseId;

  @Index()
  String? empresaId;

  @Index()
  int rowVersion = 0;

  String nome = '';

  /// Nome em minúsculas e sem espaços nas pontas, para detectar duplicatas.
  @Index()
  String nomeChave = '';

  bool syncPending = false;
  bool pendingDelete = false;
}
