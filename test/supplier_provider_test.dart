import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:venstoque/models/local/catalogo_model.dart';
import 'package:venstoque/models/local/produto_model.dart';
import 'package:venstoque/models/local/sync_state_model.dart';
import 'package:venstoque/providers/supplier_provider.dart';

void main() {
  const empresaId = 'empresa-teste';

  late Directory directory;
  late Isar isar;
  late SupplierProvider provider;

  Future<List<SyncMutationLocal>> mutations() =>
      isar.syncMutationLocals.filter().entityEqualTo('fornecedores').findAll();

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('venstoque_supplier_');
    isar = await Isar.open(
      [
        ProdutoLocalSchema,
        CatalogoLocalSchema,
        SyncStateLocalSchema,
        SyncMutationLocalSchema,
        SyncConflictLocalSchema,
      ],
      directory: directory.path,
      name: 'supplier_provider_${DateTime.now().microsecondsSinceEpoch}',
    );
    provider = SupplierProvider(isar, empresaId: empresaId);
    await provider.load();
  });

  tearDown(() async {
    provider.dispose();
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test('empresa vazia lança ArgumentError', () {
    expect(() => SupplierProvider(isar, empresaId: ' '), throwsArgumentError);
  });

  test('add cria o fornecedor e enfileira um insert', () async {
    final name = await provider.add('Rasha');

    expect(name, 'Rasha');
    expect(provider.names, ['Rasha']);
    final queued = await mutations();
    expect(queued, hasLength(1));
    expect(queued.single.operation, 'insert');
    expect(queued.single.payloadJson, contains('Rasha'));
  });

  test('add de nome equivalente devolve o existente sem duplicar', () async {
    await provider.add('Rasha');

    final name = await provider.add('rasha ');

    expect(name, 'Rasha');
    expect(provider.names, ['Rasha']);
    expect(await mutations(), hasLength(1));
  });

  test('add com nome só de espaços lança ArgumentError', () async {
    await expectLater(provider.add('   '), throwsArgumentError);
    expect(provider.names, isEmpty);
    expect(await mutations(), isEmpty);
  });

  test('add seguido de rename antes do sync deixa um só insert', () async {
    await provider.add('Rasha');
    await provider.rename('Rasha', 'Rasha Ltda');

    expect(provider.names, ['Rasha Ltda']);
    final queued = await mutations();
    expect(queued, hasLength(1));
    expect(queued.single.operation, 'insert');
    expect(queued.single.payloadJson, contains('Rasha Ltda'));
  });

  test('add seguido de remove antes do sync deixa a fila vazia', () async {
    await provider.add('Rasha');
    await provider.remove('Rasha');

    expect(provider.names, isEmpty);
    expect(await isar.catalogoLocals.count(), 0);
    expect(await mutations(), isEmpty);
  });

  test('rename de fornecedor sincronizado enfileira update com versão base',
      () async {
    await isar.writeTxn(() => isar.catalogoLocals.put(CatalogoLocal()
      ..tipo = 'fornecedores'
      ..empresaId = empresaId
      ..supabaseId = 'remoto-1'
      ..rowVersion = 3
      ..nome = 'Smart'
      ..nomeChave = 'smart'));
    await provider.load();

    await provider.rename('Smart', 'Smart Mania');

    final queued = await mutations();
    expect(queued.single.operation, 'update');
    expect(queued.single.remoteId, 'remoto-1');
    expect(queued.single.baseRowVersion, 3);
    expect(provider.names, ['Smart Mania']);
  });

  test('rename para nome de outro fornecedor lança ArgumentError', () async {
    await provider.add('Rasha');
    await provider.add('Smart');

    await expectLater(provider.rename('Smart', 'RASHA'), throwsArgumentError);
    expect(provider.names, ['Rasha', 'Smart']);
  });

  test('remove de sincronizado marca pendingDelete e preserva produtos',
      () async {
    await isar.writeTxn(() async {
      await isar.catalogoLocals.put(CatalogoLocal()
        ..tipo = 'fornecedores'
        ..empresaId = empresaId
        ..supabaseId = 'remoto-1'
        ..rowVersion = 2
        ..nome = 'Rasha'
        ..nomeChave = 'rasha');
      await isar.produtoLocals.put(ProdutoLocal()
        ..empresaId = empresaId
        ..nome = 'Caneca'
        ..fornecedor = 'Rasha');
    });
    await provider.load();

    await provider.remove('Rasha');

    expect(provider.names, isEmpty);
    final queued = await mutations();
    expect(queued.single.operation, 'delete');
    expect(queued.single.baseRowVersion, 2);
    final product = (await isar.produtoLocals.where().findAll()).single;
    expect(product.fornecedor, 'Rasha');
  });

  test('names não mistura empresas e vem ordenado sem distinção de caixa',
      () async {
    await isar.writeTxn(() => isar.catalogoLocals.putAll([
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = 'outra'
            ..nome = 'Alheio'
            ..nomeChave = 'alheio',
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = empresaId
            ..nome = 'beta'
            ..nomeChave = 'beta',
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = empresaId
            ..nome = 'Alfa'
            ..nomeChave = 'alfa',
        ]));

    await provider.load();

    expect(provider.names, ['Alfa', 'beta']);
  });

  test('names não repete nomes equivalentes que chegaram duplicados', () async {
    await isar.writeTxn(() => isar.catalogoLocals.putAll([
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = empresaId
            ..nome = 'Rasha'
            ..nomeChave = 'rasha',
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = empresaId
            ..supabaseId = 'r1'
            ..nome = 'Rasha'
            ..nomeChave = 'rasha',
        ]));

    await provider.load();

    expect(provider.names, ['Rasha']);
  });
}
