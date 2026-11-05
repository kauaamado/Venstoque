import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:venstoque/models/catalogo_tipo.dart';
import 'package:venstoque/models/local/catalogo_model.dart';
import 'package:venstoque/models/local/sync_state_model.dart';
import 'package:venstoque/services/catalogo_sync.dart';
import 'package:venstoque/services/local_database.dart';
import 'package:venstoque/services/sync_mutation_queue.dart';

void main() {
  const empresaId = 'empresa-1';

  late Directory directory;
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('venstoque_sync_forn_');
    isar = await LocalDatabase.init(directory: directory.path);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  Future<CatalogoLocal> local(
    String nome, {
    String? remoteId,
    String empresa = empresaId,
    bool pending = false,
    bool pendingDelete = false,
    int version = 0,
  }) async {
    final item = CatalogoLocal()
      ..tipo = 'fornecedores'
      ..empresaId = empresa
      ..supabaseId = remoteId
      ..rowVersion = version
      ..nome = nome
      ..nomeChave = nome.trim().toLowerCase()
      ..syncPending = pending
      ..pendingDelete = pendingDelete;
    await isar.writeTxn(() => isar.catalogoLocals.put(item));
    return item;
  }

  Future<SyncMutationLocal> mutation(CatalogoLocal item, String op) async {
    final m = SyncMutationLocal()
      ..tenantId = empresaId
      ..operationId = 'op-${item.id}-$op'
      ..entity = 'fornecedores'
      ..operation = op
      ..localId = item.id
      ..remoteId = item.supabaseId;
    await isar.writeTxn(() => isar.syncMutationLocals.put(m));
    return m;
  }

  group('applyRemoteFornecedores', () {
    test('cria o registro local a partir da linha remota', () async {
      final seen = await applyRemoteCatalogo(
        isar: isar,
        tipo: CatalogoTipo.fornecedores,
        empresaId: empresaId,
        rows: [
          {'id': 'r1', 'nome': ' Rasha ', 'row_version': 4},
        ],
      );

      expect(seen, {'r1'});
      final saved = (await isar.catalogoLocals.where().findAll()).single;
      expect(saved.supabaseId, 'r1');
      expect(saved.empresaId, empresaId);
      expect(saved.rowVersion, 4);
      expect(saved.nome, 'Rasha');
      expect(saved.nomeChave, 'rasha');
      expect(saved.syncPending, isFalse);
    });

    test('atualiza por supabaseId sem duplicar', () async {
      await local('Antigo', remoteId: 'r1', version: 1);

      await applyRemoteCatalogo(
        isar: isar,
        tipo: CatalogoTipo.fornecedores,
        empresaId: empresaId,
        rows: [
          {'id': 'r1', 'nome': 'Novo', 'row_version': 2},
        ],
      );

      final all = await isar.catalogoLocals.where().findAll();
      expect(all, hasLength(1));
      expect(all.single.nome, 'Novo');
      expect(all.single.rowVersion, 2);
    });

    test('não sobrescreve registro com alteração local pendente', () async {
      await local('Meu nome', remoteId: 'r1', pending: true, version: 1);

      await applyRemoteCatalogo(
        isar: isar,
        tipo: CatalogoTipo.fornecedores,
        empresaId: empresaId,
        rows: [
          {'id': 'r1', 'nome': 'Remoto', 'row_version': 9},
        ],
      );

      final saved = (await isar.catalogoLocals.where().findAll()).single;
      expect(saved.nome, 'Meu nome');
      expect(saved.rowVersion, 1);
    });
  });

  test('pull adota o id remoto de um insert local equivalente e pendente',
      () async {
    final pending = await local('Rasha', pending: true);
    await mutation(pending, 'insert');

    final seen = await applyRemoteCatalogo(
      isar: isar,
      empresaId: empresaId,
      tipo: CatalogoTipo.fornecedores,
      rows: [
        {'id': 'r1', 'nome': 'rasha', 'row_version': 2},
      ],
    );

    expect(seen, {'r1'});
    final all = await isar.catalogoLocals.where().findAll();
    expect(all, hasLength(1));
    expect(all.single.id, pending.id);
    expect(all.single.supabaseId, 'r1');
    expect(all.single.rowVersion, 2);
    expect(all.single.syncPending, isFalse);
    expect(await isar.syncMutationLocals.count(), 0);
  });

  group('reconcileFornecedores', () {
    test(
        'remove o que sumiu do servidor e preserva pendentes e outras empresas',
        () async {
      await local('Some', remoteId: 'sumiu');
      await local('Fica', remoteId: 'fica');
      await local('Pendente', remoteId: 'pend', pending: true);
      await local('Sem delete', remoteId: 'del', pendingDelete: true);
      await local('Nunca enviado');
      await local('Outra', remoteId: 'outra', empresa: 'empresa-2');

      await reconcileCatalogo(
        isar: isar,
        empresaId: empresaId,
        tipo: CatalogoTipo.fornecedores,
        remoteIds: {'fica'},
      );

      final names = (await isar.catalogoLocals.where().findAll())
          .map((item) => item.nome)
          .toSet();
      expect(
          names, {'Fica', 'Pendente', 'Sem delete', 'Nunca enviado', 'Outra'});
    });
  });

  group('completeFornecedorMutation', () {
    test('insert grava supabaseId e versão e limpa as flags', () async {
      final item = await local('Rasha', pending: true);
      final m = await mutation(item, 'insert');

      await isar.writeTxn(() => completeCatalogoMutation(
            isar: isar,
            mutation: m,
            remoteId: 'r1',
            rowVersion: 1,
          ));

      final saved = await isar.catalogoLocals.get(item.id);
      expect(saved?.supabaseId, 'r1');
      expect(saved?.rowVersion, 1);
      expect(saved?.syncPending, isFalse);
    });

    test('delete apaga o registro local', () async {
      final item = await local('Rasha', remoteId: 'r1', pendingDelete: true);
      final m = await mutation(item, 'delete');

      await isar.writeTxn(() => completeCatalogoMutation(
            isar: isar,
            mutation: m,
            remoteId: 'r1',
            rowVersion: 3,
          ));

      expect(await isar.catalogoLocals.count(), 0);
    });

    test('dois inserts mesclados no servidor deixam um só registro local',
        () async {
      final first = await local('Rasha', pending: true);
      final second = await local('rasha ', pending: true);
      final m1 = await mutation(first, 'insert');
      final m2 = await mutation(second, 'insert');

      await isar.writeTxn(() async {
        await completeCatalogoMutation(
            isar: isar, mutation: m1, remoteId: 'r1', rowVersion: 1);
        await completeCatalogoMutation(
            isar: isar, mutation: m2, remoteId: 'r1', rowVersion: 1);
      });

      final all = await isar.catalogoLocals.where().findAll();
      expect(all, hasLength(1));
      expect(all.single.supabaseId, 'r1');
      expect(all.single.nome, 'Rasha');
    });
  });

  group('fila de fornecedores já sincronizados', () {
    Future<List<SyncMutationLocal>> queued() => isar.syncMutationLocals
        .filter()
        .entityEqualTo('fornecedores')
        .findAll();

    test('dois renames seguidos viram um só update com o nome final', () async {
      final item = await local('A', remoteId: 'r1', version: 3);
      await isar.writeTxn(() async {
        item.nome = 'B';
        await SyncMutationQueue.queueCatalogo(
            isar: isar,
            tenantId: empresaId,
            tipo: CatalogoTipo.fornecedores,
            item: item);
        item.nome = 'C';
        await SyncMutationQueue.queueCatalogo(
            isar: isar,
            tenantId: empresaId,
            tipo: CatalogoTipo.fornecedores,
            item: item);
      });

      final items = await queued();
      expect(items, hasLength(1));
      expect(items.single.operation, 'update');
      expect(items.single.baseRowVersion, 3);
      expect(items.single.payloadJson, contains('"C"'));
    });

    test('rename seguido de remove deixa só o delete', () async {
      final item = await local('A', remoteId: 'r1', version: 3);
      await isar.writeTxn(() async {
        item.nome = 'B';
        await SyncMutationQueue.queueCatalogo(
            isar: isar,
            tenantId: empresaId,
            tipo: CatalogoTipo.fornecedores,
            item: item);
        item.pendingDelete = true;
        await SyncMutationQueue.queueCatalogo(
            isar: isar,
            tenantId: empresaId,
            tipo: CatalogoTipo.fornecedores,
            item: item);
      });

      final items = await queued();
      expect(items, hasLength(1));
      expect(items.single.operation, 'delete');
    });

    test('concluir um update não limpa pendências de outra mutation fila',
        () async {
      final item =
          await local('A', remoteId: 'r1', pending: true, pendingDelete: true);
      final update = await mutation(item, 'update');
      await mutation(item, 'delete');

      await isar.writeTxn(() async {
        update.state = 'completed';
        await isar.syncMutationLocals.put(update);
        await completeCatalogoMutation(
            isar: isar, mutation: update, remoteId: 'r1', rowVersion: 4);
      });

      final saved = await isar.catalogoLocals.get(item.id);
      expect(saved?.rowVersion, 4);
      expect(saved?.pendingDelete, isTrue);
      expect(saved?.syncPending, isTrue);
    });
  });

  group('releaseRejectedCatalogo', () {
    test('insert rejeitado descarta o item local para o pull trazer o remoto',
        () async {
      final item = await local('Rasha', pending: true);
      final m = await mutation(item, 'insert');

      await releaseRejectedCatalogo(isar: isar, mutation: m);

      expect(await isar.catalogoLocals.count(), 0);
    });

    test('update rejeitado libera o item para o pull sobrescrevê-lo', () async {
      final item = await local('Meu', remoteId: 'r1', pending: true);
      final m = await mutation(item, 'update');

      await releaseRejectedCatalogo(isar: isar, mutation: m);

      final saved = await isar.catalogoLocals.get(item.id);
      expect(saved?.syncPending, isFalse);
      expect(saved?.pendingDelete, isFalse);

      await applyRemoteCatalogo(
        isar: isar,
        empresaId: empresaId,
        tipo: CatalogoTipo.fornecedores,
        rows: [
          {'id': 'r1', 'nome': 'Remoto', 'row_version': 5},
        ],
      );
      expect((await isar.catalogoLocals.get(item.id))?.nome, 'Remoto');
    });
  });

  group('partitionOutbox', () {
    test('fornecedores e estoque nunca entram no lote genérico', () {
      SyncMutationLocal m(String entity) =>
          SyncMutationLocal()..entity = entity;
      final partition = partitionOutbox([
        m('clientes'),
        m('fornecedores'),
        m('estoque'),
        m('venda_graph'),
        m('produtos'),
      ]);

      expect(partition.generic.map((x) => x.entity), ['clientes', 'produtos']);
      expect(partition.stock.map((x) => x.entity), ['estoque']);
      expect(partition.catalogos.map((x) => x.entity), ['fornecedores']);
    });
  });
}
