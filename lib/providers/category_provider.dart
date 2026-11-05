import 'package:isar_community/isar.dart';

import '../models/catalogo_tipo.dart';
import 'catalog_provider.dart';

/// Catálogo de categorias de produto da empresa.
class CategoryProvider extends CatalogProvider {
  CategoryProvider(Isar isar, {required String empresaId})
      : super(isar, CatalogoTipo.categorias, empresaId: empresaId);
}
