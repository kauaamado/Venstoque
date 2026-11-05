import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:venstoque/models/local/produto_model.dart';
import 'package:venstoque/models/local/sync_state_model.dart';
import 'package:venstoque/providers/category_provider.dart';
import 'package:venstoque/providers/supplier_provider.dart';
import 'package:venstoque/services/local_database.dart';

void main() {
  const empresaId = 'empresa-teste';

  late Directory directory;
  late Isar isar;
  late SupplierProvider suppliers;
  late CategoryProvider categories;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('venstoque_catalog_');
    isar = await LocalDatabase.init(directory: directory.path);
    suppliers = SupplierProvider(isar, empresaId: empresaId);
    categories = CategoryProvider(isar, empresaId: empresaId);
    await suppliers.load();
    await categories.load();
  });

  tearDown(() async {
    suppliers.dispose();
    categories.dispose();
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  Future<ProdutoLocal> product(
    String nome, {
    String fornecedor = '',
    String categoria = '',
    String empresa = empresaId,
  }) async {
    final item = ProdutoLocal()
      ..empresaId = empresa
      ..nome = nome
      ..fornecedor = fornecedor
      ..categoria = categoria;
    await isar.writeTxn(() => isar.produtoLocals.put(item));
    return item;
  }

  test('fornecedor e categoria com o mesmo nome coexistem separados', () async {
    await suppliers.add('Outros');
    await categories.add('Outros');

    expect(suppliers.names, ['Outros']);
    expect(categories.names, ['Outros']);
    final queued = await isar.syncMutationLocals.where().findAll();
    expect(queued.map((m) => m.entity).toSet(), {'fornecedores', 'categorias'});
  });

  test('renomear categoria atualiza só a categoria dos produtos vinculados',
      () async {
    await categories.add('Copos');
    final cup = await product('Copo', fornecedor: 'Copos', categoria: 'copos');
    final mug = await product('Caneca', categoria: 'Canecas');
    final foreign = await product('Alheio', categoria: 'Copos', empresa: 'x');

    await categories.rename('Copos', 'Copos Térmicos');

    expect((await isar.produtoLocals.get(cup.id))?.categoria, 'Copos Térmicos');
    expect((await isar.produtoLocals.get(cup.id))?.fornecedor, 'Copos');
    expect((await isar.produtoLocals.get(mug.id))?.categoria, 'Canecas');
    expect((await isar.produtoLocals.get(foreign.id))?.categoria, 'Copos');
  });

  test('renomear fornecedor corrige o payload de produtos ainda na fila',
      () async {
    await suppliers.add('Rasha');
    final item = await product('Camisa', fornecedor: 'Rasha');
    final mutation = SyncMutationLocal()
      ..tenantId = empresaId
      ..operationId = 'op-produto'
      ..entity = 'produtos'
      ..operation = 'update'
      ..localId = item.id
      ..payloadJson = jsonEncode({'nome': 'Camisa', 'fornecedor': 'rasha'});
    await isar.writeTxn(() => isar.syncMutationLocals.put(mutation));

    await suppliers.rename('Rasha', 'Rasha Ltda');

    final saved = await isar.syncMutationLocals.get(mutation.id);
    final payload = jsonDecode(saved!.payloadJson) as Map<String, dynamic>;
    expect(payload['fornecedor'], 'Rasha Ltda');
    expect(payload['nome'], 'Camisa');
    expect((await isar.produtoLocals.get(item.id))?.fornecedor, 'Rasha Ltda');
  });

  test('usageCount conta produtos do catálogo sem distinção de caixa',
      () async {
    await product('A', fornecedor: 'Rasha');
    await product('B', fornecedor: ' rasha ');
    await product('C', fornecedor: 'Outro');
    await product('D', fornecedor: 'Rasha', empresa: 'x');

    expect(await suppliers.usageCount('RASHA'), 2);
    expect(await categories.usageCount('Rasha'), 0);
  });
}
