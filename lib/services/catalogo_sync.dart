import 'package:isar_community/isar.dart';

import '../models/catalogo_tipo.dart';
import '../models/local/catalogo_model.dart';
import '../models/local/sync_state_model.dart';

/// Separa a outbox por destino: catálogos, estoque e lote genérico.
class OutboxPartition {
  const OutboxPartition({
    required this.generic,
    required this.stock,
    required this.catalogos,
  });

  final List<SyncMutationLocal> generic;
  final List<SyncMutationLocal> stock;

  /// Mutations de fornecedores e categorias (enviadas por RPC própria).
  final List<SyncMutationLocal> catalogos;

  List<SyncMutationLocal> catalogosOf(CatalogoTipo tipo) =>
      catalogos.where((mutation) => mutation.entity == tipo.entity).toList();
}

OutboxPartition partitionOutbox(List<SyncMutationLocal> mutations) {
  return OutboxPartition(
    generic: mutations
        .where(
          (mutation) =>
              mutation.entity != 'estoque' &&
              mutation.entity != 'venda_graph' &&
              mutation.entity != 'troca_venda' &&
              mutation.entity != 'venda_metadata' &&
              mutation.entity != 'venda_cancel' &&
              !CatalogoTipo.isCatalogEntity(mutation.entity),
        )
        .toList(),
    stock: mutations.where((mutation) => mutation.entity == 'estoque').toList(),
    catalogos: mutations
        .where((mutation) => CatalogoTipo.isCatalogEntity(mutation.entity))
        .toList(),
  );
}

/// Aplica as linhas remotas ao Isar e devolve os IDs remotos vistos.
/// Registros com alteração local pendente não são sobrescritos.
Future<Set<String>> applyRemoteCatalogo({
  required Isar isar,
  required String empresaId,
  required CatalogoTipo tipo,
  required List<Map<String, dynamic>> rows,
}) async {
  final seen = <String>{};
  final existing = await _ofTipo(isar, empresaId, tipo);
  final byRemoteId = <String, CatalogoLocal>{
    for (final item in existing)
      if (item.supabaseId != null) item.supabaseId!: item,
  };
  // Inserts locais ainda sem id remoto, por nome equivalente.
  final unsyncedByKey = <String, CatalogoLocal>{
    for (final item in existing)
      if (item.supabaseId == null && !item.pendingDelete) item.nomeChave: item,
  };
  final adoptedLocalIds = <int>[];

  final toSave = <CatalogoLocal>[];
  for (final row in rows) {
    final remoteId = row['id']?.toString();
    if (remoteId == null || remoteId.isEmpty) continue;
    seen.add(remoteId);

    final current = byRemoteId[remoteId];
    if (current != null && (current.syncPending || current.pendingDelete)) {
      continue;
    }
    final name = row['nome']?.toString().trim() ?? '';
    if (name.isEmpty) continue;

    // Outro aparelho já criou este nome: adota o registro remoto no lugar do
    // insert local equivalente, em vez de listar o item duas vezes.
    final twin =
        current == null ? unsyncedByKey.remove(name.toLowerCase()) : null;
    if (twin != null) adoptedLocalIds.add(twin.id);

    final item = current ?? twin ?? CatalogoLocal();
    item
      ..tipo = tipo.entity
      ..supabaseId = remoteId
      ..empresaId = empresaId
      ..rowVersion = _asInt(row['row_version'], fallback: 1)
      ..nome = name
      ..nomeChave = name.toLowerCase()
      ..syncPending = false
      ..pendingDelete = false;
    toSave.add(item);
    byRemoteId[remoteId] = item;
  }

  if (toSave.isNotEmpty) {
    await isar.writeTxn(() async {
      await isar.catalogoLocals.putAll(toSave);
      for (final localId in adoptedLocalIds) {
        await isar.syncMutationLocals
            .filter()
            .tenantIdEqualTo(empresaId)
            .entityEqualTo(tipo.entity)
            .localIdEqualTo(localId)
            .stateEqualTo('queued')
            .deleteAll();
      }
    });
  }
  return seen;
}

/// Remove os itens locais já sincronizados que sumiram do servidor.
Future<void> reconcileCatalogo({
  required Isar isar,
  required String empresaId,
  required CatalogoTipo tipo,
  required Set<String> remoteIds,
}) async {
  final items = await _ofTipo(isar, empresaId, tipo);
  final stale = items
      .where(
        (item) =>
            item.supabaseId != null &&
            !remoteIds.contains(item.supabaseId) &&
            !item.syncPending &&
            !item.pendingDelete,
      )
      .map((item) => item.id)
      .toList();
  if (stale.isEmpty) return;
  await isar.writeTxn(() => isar.catalogoLocals.deleteAll(stale));
}

/// Aplica o resultado de uma mutation concluída ao registro local.
/// Deve ser chamada dentro de uma transação de escrita do Isar.
///
/// Se o servidor mesclou o insert com um item equivalente que já tem
/// registro local, o duplicado local é descartado.
Future<void> completeCatalogoMutation({
  required Isar isar,
  required SyncMutationLocal mutation,
  required String? remoteId,
  required int rowVersion,
}) async {
  final localId = mutation.localId;
  if (localId == null) return;
  final item = await isar.catalogoLocals.get(localId);
  if (item == null) return;

  if (mutation.operation == 'delete') {
    await isar.catalogoLocals.delete(item.id);
    return;
  }

  final resolvedRemoteId = remoteId ?? item.supabaseId;
  if (resolvedRemoteId != null) {
    final twin = await isar.catalogoLocals
        .filter()
        .tipoEqualTo(item.tipo)
        .supabaseIdEqualTo(resolvedRemoteId)
        .not()
        .idEqualTo(item.id)
        .findFirst();
    if (twin != null) {
      await isar.syncMutationLocals
          .filter()
          .entityEqualTo(item.tipo)
          .localIdEqualTo(item.id)
          .stateEqualTo('queued')
          .deleteAll();
      await isar.catalogoLocals.delete(item.id);
      return;
    }
  }

  // Se ainda há outra mutation na fila para este item, mantém as pendências.
  final hasQueued = await isar.syncMutationLocals
          .filter()
          .entityEqualTo(item.tipo)
          .localIdEqualTo(item.id)
          .stateEqualTo('queued')
          .not()
          .idEqualTo(mutation.id)
          .count() >
      0;
  item
    ..supabaseId = resolvedRemoteId
    ..rowVersion = rowVersion;
  if (!hasQueued) {
    item
      ..syncPending = false
      ..pendingDelete = false;
  }
  await isar.catalogoLocals.put(item);
}

/// Trata uma mutation de catálogo rejeitada pelo servidor (nome duplicado ou
/// versão conflitante): descarta a alteração local para o próximo pull trazer
/// o estado do servidor, em vez de deixar o item pendente para sempre.
/// Deve ser chamada fora de uma transação do Isar.
Future<void> releaseRejectedCatalogo({
  required Isar isar,
  required SyncMutationLocal mutation,
}) async {
  final localId = mutation.localId;
  if (localId == null) return;
  await isar.writeTxn(() async {
    final item = await isar.catalogoLocals.get(localId);
    if (item == null) return;
    if (item.supabaseId == null) {
      await isar.catalogoLocals.delete(item.id);
      return;
    }
    item
      ..syncPending = false
      ..pendingDelete = false;
    await isar.catalogoLocals.put(item);
  });
}

Future<List<CatalogoLocal>> _ofTipo(
  Isar isar,
  String empresaId,
  CatalogoTipo tipo,
) {
  return isar.catalogoLocals
      .filter()
      .empresaIdEqualTo(empresaId)
      .tipoEqualTo(tipo.entity)
      .findAll();
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
