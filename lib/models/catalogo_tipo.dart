/// Catálogos por empresa sincronizados com o Supabase.
enum CatalogoTipo {
  fornecedores(
    entity: 'fornecedores',
    pageRpc: 'sync_fornecedores_page',
    batchRpc: 'sync_apply_fornecedores_batch',
    stage: 'fornecedores',
  ),
  categorias(
    entity: 'categorias',
    pageRpc: 'sync_categorias_page',
    batchRpc: 'sync_apply_categorias_batch',
    stage: 'categorias',
  );

  const CatalogoTipo({
    required this.entity,
    required this.pageRpc,
    required this.batchRpc,
    required this.stage,
  });

  /// Valor de `SyncMutationLocal.entity` e de `CatalogoLocal.tipo`.
  final String entity;
  final String pageRpc;
  final String batchRpc;

  /// Sufixo dos rótulos dos estágios de sync (`push <stage>`).
  final String stage;

  static CatalogoTipo? fromEntity(String entity) {
    for (final tipo in values) {
      if (tipo.entity == entity) return tipo;
    }
    return null;
  }

  static bool isCatalogEntity(String entity) => fromEntity(entity) != null;
}
