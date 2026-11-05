import 'package:isar_community/isar.dart';

import '../models/catalogo_tipo.dart';
import 'catalog_provider.dart';

/// Catálogo de fornecedores da empresa.
class SupplierProvider extends CatalogProvider {
  SupplierProvider(Isar isar, {required String empresaId})
      : super(isar, CatalogoTipo.fornecedores, empresaId: empresaId);
}
