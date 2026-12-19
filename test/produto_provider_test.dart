import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:venstoque/models/estoque_model.dart';
import 'package:venstoque/models/local/cliente_model.dart';
import 'package:venstoque/models/local/item_venda_model.dart';
import 'package:venstoque/models/local/produto_model.dart';
import 'package:venstoque/models/local/venda_model.dart';
import 'package:venstoque/models/local/sync_state_model.dart';
import 'package:venstoque/models/produto_model.dart';
import 'package:venstoque/providers/stock_provider.dart';

void main() {
  const empresaId = 'empresa-teste';

  late Directory directory;
  late Isar isar;
  late StockProvider provider;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'venstoque_product_provider_',
    );
    isar = await Isar.open(
      [
        ClienteLocalSchema,
        ProdutoLocalSchema,
        VendaLocalSchema,
        ItemVendaLocalSchema,
        SyncStateLocalSchema,
        SyncMutationLocalSchema,
        SyncConflictLocalSchema,
      ],
      directory: directory.path,
      name: 'product_provider_${DateTime.now().microsecondsSinceEpoch}',
    );
    provider = StockProvider(isar, empresaId: empresaId);
    await provider.loadProducts();
  });

  tearDown(() async {
    provider.dispose();
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test('cria e atualiza produtos somente no Isar', () async {
    await provider.addProduct(
      const ProdutoModel(
        nome: '  Produto local  ',
        categoria: ' Categoria ',
        fornecedor: ' Fornecedor ',
        precoCusto: 10,
        valorVenda: 20,
        quantidadeEstoque: 2,
      ),
    );

    final stored = await isar.produtoLocals.where().findFirst();
    expect(stored, isNotNull);
    expect(stored!.supabaseId, isNull);
    expect(stored.empresaId, empresaId);
    expect(stored.nome, 'Produto local');
    expect(provider.products.single.localId, stored.id.toString());

    await isar.writeTxn(() async {
      stored.supabaseId = 'uuid-remoto';
      await isar.produtoLocals.put(stored);
    });

    await provider.updateProduct(
      ProdutoModel(
        localId: stored.id.toString(),
        id: 'uuid-alterado-pela-ui',
        nome: 'Produto atualizado',
        categoria: 'Nova categoria',
        fornecedor: 'Novo fornecedor',
        precoCusto: 12,
        valorVenda: 25,
        quantidadeEstoque: 4,
      ),
    );

    final updated = await isar.produtoLocals.get(stored.id);
    expect(updated, isNotNull);
    expect(updated!.nome, 'Produto atualizado');
    expect(updated.supabaseId, 'uuid-remoto');
    expect(updated.empresaId, empresaId);
    expect(updated.syncPending, isTrue);
    expect(provider.products.single.nome, 'Produto atualizado');
  });

  test('mantém tombstone ao remover produto já sincronizado', () async {
    final product = ProdutoLocal()
      ..empresaId = empresaId
      ..supabaseId = 'uuid-remoto'
      ..nome = 'Produto remoto';
    await isar.writeTxn(() => isar.produtoLocals.put(product));

    final result = await provider.deleteProduct(product.id.toString());
    final stored = await isar.produtoLocals.get(product.id);

    expect(result, ProductDeleteResult.deleted);
    expect(stored, isNotNull);
    expect(stored!.pendingDelete, isTrue);
    expect(stored.ativo, isFalse);
    expect(provider.products, isEmpty);
  });

  test('registra entrada atualizando estoque e preços localmente', () async {
    final product = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Produto com estoque'
      ..quantidadeEstoque = 3
      ..precoCusto = 10
      ..valorVenda = 20;
    await isar.writeTxn(() => isar.produtoLocals.put(product));

    await provider.registerEntry(
      EstoqueModel(
        produtoId: product.id.toString(),
        quantidade: 5,
        custoUnitario: 12,
        fornecedor: 'Fornecedor atualizado',
        complemento: '',
        novoValorVenda: 24,
      ),
      24,
    );

    final updated = await isar.produtoLocals.get(product.id);
    expect(updated!.quantidadeEstoque, 8);
    // Custo médio ponderado: (3 × 10 + 5 × 12) / 8 = 11,25.
    expect(updated.precoCusto, closeTo(11.25, 0.0001));
    expect(updated.valorVenda, 24);
    expect(updated.fornecedor, 'Fornecedor atualizado');
  });

  test('filtra tenant e produtos inativos e ordena pelo nome', () async {
    final second = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Zeta';
    final first = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Alfa';
    final inactive = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Inativo'
      ..ativo = false;
    final otherTenant = ProdutoLocal()
      ..empresaId = 'outra-empresa'
      ..nome = 'Outro tenant';
    final tenantless = ProdutoLocal()..nome = 'Sem tenant';

    await isar.writeTxn(() async {
      await isar.produtoLocals.putAll([
        second,
        first,
        inactive,
        otherTenant,
        tenantless,
      ]);
    });
    await provider.loadProducts();

    expect(provider.products.map((product) => product.nome), ['Alfa', 'Zeta']);
  });

  test('remove produto sem itens e desativa produto vinculado', () async {
    final unlinked = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Sem itens';
    final linked = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Com itens';
    final item = ItemVendaLocal()..quantidade = 1;
    item.produto.value = linked;

    await isar.writeTxn(() async {
      await isar.produtoLocals.putAll([unlinked, linked]);
      await isar.itemVendaLocals.put(item);
      await item.produto.save();
    });

    final removed = await provider.deleteProduct(unlinked.id.toString());
    final deactivated = await provider.deleteProduct(linked.id.toString());

    expect(removed, ProductDeleteResult.deleted);
    expect(deactivated, ProductDeleteResult.deactivated);
    expect(await isar.produtoLocals.get(unlinked.id), isNull);

    final linkedStored = await isar.produtoLocals.get(linked.id);
    expect(linkedStored, isNotNull);
    expect(linkedStored!.ativo, isFalse);
    await item.produto.load();
    expect(item.produto.value?.id, linked.id);
    expect(provider.products, isEmpty);
  });

  test('watchLazy atualiza a lista após escrita externa', () async {
    final product = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Inserido fora do provider';

    await isar.writeTxn(() => isar.produtoLocals.put(product));
    await _waitUntil(
      () => provider.products.any(
        (item) => item.localId == product.id.toString(),
      ),
    );

    expect(provider.products.single.nome, 'Inserido fora do provider');
  });

  test('registerEntry calcula custo medio ponderado movel corretamente',
      () async {
    const initialProduct = ProdutoModel(
      nome: 'Perfume Teste',
      categoria: 'Perfumes',
      fornecedor: 'Fornecedor A',
      precoCusto: 20.0,
      valorVenda: 50.0,
      quantidadeEstoque: 10,
    );

    await provider.addProduct(initialProduct);
    final saved = provider.products.single;

    final entry = EstoqueModel(
      produtoId: saved.localId!,
      quantidade: 10,
      custoUnitario: 40.0,
      fornecedor: 'Fornecedor B',
      complemento: '',
      novoValorVenda: 60.0,
    );

    await provider.registerEntry(entry, 60.0);

    final updated = provider.products.single;
    expect(updated.quantidadeEstoque, 20);
    expect(updated.precoCusto, 30.0); // (10 * 20 + 10 * 40) / 20 = 30.0
    expect(updated.valorVenda, 60.0);
    expect(updated.fornecedor, 'Fornecedor B');
  });

  test('preserva e enfileira atributos de mídia, cor e anúncios', () async {
    const product = ProdutoModel(
      nome: 'Bolsa Teste',
      categoria: 'Bolsas',
      fornecedor: 'Fornecedor A',
      cor: 'Preto',
      precoCusto: 80.0,
      valorVenda: 150.0,
      quantidadeEstoque: 5,
      imagemUrl: 'https://example.com/capa.webp',
      fotos: [
        'https://example.com/capa.webp',
        'https://example.com/detalhe.webp',
      ],
      descricao: 'Bolsa estruturada com alça removível',
      anunciadoFb: true,
      anunciadoOlx: true,
    );

    await provider.addProduct(product);

    final stored = provider.products.single;
    expect(stored.cor, 'Preto');
    expect(stored.imagemUrl, 'https://example.com/capa.webp');
    expect(
      stored.fotos,
      ['https://example.com/capa.webp', 'https://example.com/detalhe.webp'],
    );
    expect(stored.descricao, 'Bolsa estruturada com alça removível');
    expect(stored.anunciadoFb, isTrue);
    expect(stored.anunciadoOlx, isTrue);

    final mutations = await isar.syncMutationLocals.where().findAll();
    expect(mutations, hasLength(1));
    final payload =
        jsonDecode(mutations.single.payloadJson) as Map<String, dynamic>;
    expect(payload['cor'], 'Preto');
    expect(payload['imagem_url'], 'https://example.com/capa.webp');
    expect(
      payload['fotos'],
      ['https://example.com/capa.webp', 'https://example.com/detalhe.webp'],
    );
    expect(payload['descricao'], 'Bolsa estruturada com alça removível');
    expect(payload['anunciado_fb'], isTrue);
    expect(payload['anunciado_olx'], isTrue);
  });

  test('registerEntry envia delta com tipo, custo e motivo para o ledger',
      () async {
    final remoteProduct = ProdutoLocal()
      ..empresaId = empresaId
      ..supabaseId = 'prod-remote-1'
      ..nome = 'Relógio'
      ..categoria = 'Acessórios'
      ..fornecedor = 'F1'
      ..precoCusto = 10.0
      ..valorVenda = 30.0
      ..quantidadeEstoque = 1;
    await isar.writeTxn(() => isar.produtoLocals.put(remoteProduct));

    final entry = EstoqueModel(
      produtoId: remoteProduct.id.toString(),
      quantidade: 2,
      custoUnitario: 10.01,
      fornecedor: 'F1',
      complemento: 'Compra nota 123',
      novoValorVenda: 35.0,
    );

    await provider.registerEntry(entry, 35.0);

    final stored = await isar.produtoLocals.get(remoteProduct.id);
    // (1 * 1000 + 2 * 1001) / 3 = 1000.666... -> 1001 centavos = 10.01
    expect(stored!.precoCusto, 10.01);
    expect(stored.quantidadeEstoque, 3);

    final mutations = await isar.syncMutationLocals
        .filter()
        .entityEqualTo('estoque')
        .findAll();
    expect(mutations, hasLength(1));
    final payload =
        jsonDecode(mutations.single.payloadJson) as Map<String, dynamic>;
    expect(payload['tipo'], 'entrada_compra');
    expect(payload['quantidade_delta'], 2);
    expect(payload['custo_unitario_entrada'], 10.01);
    expect(payload['motivo'], 'Compra nota 123');
  });

  test('deleteProduct preenche excluidoEm ao desativar produto vendido',
      () async {
    final linked = ProdutoLocal()
      ..empresaId = empresaId
      ..nome = 'Vendido';
    final item = ItemVendaLocal()..quantidade = 1;
    item.produto.value = linked;

    await isar.writeTxn(() async {
      await isar.produtoLocals.put(linked);
      await isar.itemVendaLocals.put(item);
      await item.produto.save();
    });

    final result = await provider.deleteProduct(linked.id.toString());
    expect(result, ProductDeleteResult.deactivated);
    final stored = await isar.produtoLocals.get(linked.id);
    expect(stored!.ativo, isFalse);
    expect(stored.excluidoEm, isNotNull);
  });
}

Future<void> _waitUntil(bool Function() condition) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('A condição esperada não foi atendida a tempo.');
}
