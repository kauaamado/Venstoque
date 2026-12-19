import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:venstoque/models/local/cliente_model.dart';
import 'package:venstoque/models/local/item_venda_model.dart';
import 'package:venstoque/models/local/parcela_model.dart';
import 'package:venstoque/models/local/produto_model.dart';
import 'package:venstoque/models/local/sync_state_model.dart';
import 'package:venstoque/models/local/troca_venda_model.dart';
import 'package:venstoque/models/local/venda_model.dart';
import 'package:venstoque/providers/sale_provider.dart';

void main() {
  const empresaId = 'empresa-troca';

  late Directory directory;
  late Isar isar;
  late SaleProvider provider;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'venstoque_sale_exchange_',
    );
    isar = await Isar.open(
      [
        ClienteLocalSchema,
        ProdutoLocalSchema,
        VendaLocalSchema,
        TrocaVendaLocalSchema,
        ItemVendaLocalSchema,
        ParcelaLocalSchema,
        SyncStateLocalSchema,
        SyncMutationLocalSchema,
        SyncConflictLocalSchema,
      ],
      directory: directory.path,
      name: 'sale_exchange_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    provider = SaleProvider(isar, empresaId: empresaId);
  });

  tearDown(() async {
    provider.dispose();
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  Future<
      ({
        ClienteLocal cliente,
        ProdutoLocal frozen,
        ProdutoLocal superProd,
        VendaLocal sale
      })> seedSale() async {
    final cliente = ClienteLocal()
      ..empresaId = empresaId
      ..supabaseId = 'cli-remote-1'
      ..nome = 'Maria';
    final frozen = ProdutoLocal()
      ..empresaId = empresaId
      ..supabaseId = 'prod-frozen'
      ..nome = 'Maleta Frozen'
      ..precoCusto = 90.0
      ..valorVenda = 160.0
      ..quantidadeEstoque = 2;
    final superProd = ProdutoLocal()
      ..empresaId = empresaId
      ..supabaseId = 'prod-super'
      ..nome = 'Meninas Superpoderosas'
      ..precoCusto = 110.0
      ..valorVenda = 200.0
      ..quantidadeEstoque = 3;
    final sale = VendaLocal()
      ..empresaId = empresaId
      ..supabaseId = 'venda-remote-1'
      ..dataVenda = DateTime(2026, 12, 18)
      ..valorTotal = 160.0
      ..valorEntrada = 160.0
      ..tipoPagamento = 'a_vista'
      ..status = 'concluida';

    await isar.writeTxn(() async {
      await isar.clienteLocals.put(cliente);
      await isar.produtoLocals.putAll([frozen, superProd]);
      sale
        ..clienteLocalId = cliente.id.toString()
        ..cliente.value = cliente;
      await isar.vendaLocals.put(sale);
      await sale.cliente.save();

      final item = ItemVendaLocal()
        ..empresaId = empresaId
        ..vendaLocalId = sale.id
        ..produtoLocalId = frozen.id
        ..quantidade = 1
        ..precoUnitario = 160.0
        ..custoUnitario = 90.0
        ..custoUnitarioSnapshot = 90.0;
      item
        ..venda.value = sale
        ..produto.value = frozen;
      await isar.itemVendaLocals.put(item);
      await item.venda.save();
      await item.produto.save();
    });

    return (
      cliente: cliente,
      frozen: frozen,
      superProd: superProd,
      sale: sale,
    );
  }

  test('troca em bom estado repõe estoque, baixa novo item e é idempotente',
      () async {
    final seed = await seedSale();

    await provider.registerSaleExchange(
      saleLocalId: seed.sale.id.toString(),
      returnedItems: [
        SaleExchangeItemInput(
          produtoLocalId: seed.frozen.id.toString(),
          quantidade: 1,
          condicao: 'bom_estado',
        ),
      ],
      newItems: [
        SaleExchangeItemInput(
          produtoLocalId: seed.superProd.id.toString(),
          quantidade: 1,
        ),
      ],
      tipoAcerto: 'pagamento_avista',
      formaPagamentoAcerto: 'pix',
      motivo: 'Troca por outro tema',
      operationId: 'op-troca-1',
    );

    // Replay idempotente não pode duplicar efeito
    await provider.registerSaleExchange(
      saleLocalId: seed.sale.id.toString(),
      returnedItems: [
        SaleExchangeItemInput(
          produtoLocalId: seed.frozen.id.toString(),
          quantidade: 1,
          condicao: 'bom_estado',
        ),
      ],
      newItems: [
        SaleExchangeItemInput(
          produtoLocalId: seed.superProd.id.toString(),
          quantidade: 1,
        ),
      ],
      tipoAcerto: 'pagamento_avista',
      formaPagamentoAcerto: 'pix',
      motivo: 'Troca por outro tema',
      operationId: 'op-troca-1',
    );

    final updatedFrozen = await isar.produtoLocals.get(seed.frozen.id);
    final updatedSuper = await isar.produtoLocals.get(seed.superProd.id);
    final updatedSale = await isar.vendaLocals.get(seed.sale.id);
    final trocas = await isar.trocaVendaLocals.where().findAll();
    final mutations = await isar.syncMutationLocals
        .filter()
        .entityEqualTo('troca_venda')
        .findAll();

    expect(updatedFrozen!.quantidadeEstoque, 3);
    expect(updatedSuper!.quantidadeEstoque, 2);
    expect(updatedSale!.status, 'com_troca');
    expect(updatedSale.editadaEm, isNotNull);
    expect(trocas, hasLength(1));
    expect(trocas.single.diferenca, 40.0);
    expect(mutations, hasLength(1));

    final payload =
        jsonDecode(mutations.single.payloadJson) as Map<String, dynamic>;
    expect(payload['tipo_acerto'], 'pagamento_avista');
    expect(payload['motivo'], 'Troca por outro tema');
  });

  test('troca com avaria não repõe estoque vendável', () async {
    final seed = await seedSale();

    await provider.registerSaleExchange(
      saleLocalId: seed.sale.id.toString(),
      returnedItems: [
        SaleExchangeItemInput(
          produtoLocalId: seed.frozen.id.toString(),
          quantidade: 1,
          condicao: 'avaria',
        ),
      ],
      newItems: [
        SaleExchangeItemInput(
          produtoLocalId: seed.superProd.id.toString(),
          quantidade: 1,
        ),
      ],
      tipoAcerto: 'nova_parcela',
      motivo: 'Zíper com defeito',
      operationId: 'op-troca-avaria',
    );

    final updatedFrozen = await isar.produtoLocals.get(seed.frozen.id);
    final updatedSuper = await isar.produtoLocals.get(seed.superProd.id);
    final parcelas = await isar.parcelaLocals
        .filter()
        .vendaLocalIdEqualTo(seed.sale.id)
        .findAll();

    expect(updatedFrozen!.quantidadeEstoque, 2); // não retornou ao vendável
    expect(updatedSuper!.quantidadeEstoque, 2);
    expect(parcelas, hasLength(1));
    expect(parcelas.single.valor, 40.0);
    expect(parcelas.single.status, 'pendente');
  });

  test('editSaleMetadata atualiza campos permitidos e enfileira mutação',
      () async {
    final seed = await seedSale();

    await provider.editSaleMetadata(
      saleLocalId: seed.sale.id.toString(),
      observacoes: 'Entregar após 18h',
      tipoPagamento: 'parcelado',
      motivo: 'Ajuste de observação e forma',
      operationId: 'op-edit-1',
    );

    final updated = await isar.vendaLocals.get(seed.sale.id);
    final mutations = await isar.syncMutationLocals
        .filter()
        .entityEqualTo('venda_metadata')
        .findAll();

    expect(updated!.observacoes, 'Entregar após 18h');
    expect(updated.tipoPagamento, 'parcelado');
    expect(updated.editadaEm, isNotNull);
    expect(mutations, hasLength(1));
  });

  test('cancelSale estorna estoque, cancela parcelas pendentes e é idempotente',
      () async {
    final seed = await seedSale();
    await isar.writeTxn(() async {
      final p = ParcelaLocal()
        ..empresaId = empresaId
        ..vendaLocalId = seed.sale.id
        ..numeroParcela = 1
        ..valor = 160.0
        ..dataVencimento = DateTime(2027, 1, 18)
        ..status = 'pendente';
      p.venda.value = seed.sale;
      await isar.parcelaLocals.put(p);
      await p.venda.save();
    });

    await provider.cancelSale(
      saleLocalId: seed.sale.id.toString(),
      motivo: 'Cliente desistiu',
      operationId: 'op-cancel-1',
    );
    // Replay idempotente não pode estornar estoque duas vezes
    await provider.cancelSale(
      saleLocalId: seed.sale.id.toString(),
      motivo: 'Cliente desistiu',
      operationId: 'op-cancel-1',
    );

    final updatedSale = await isar.vendaLocals.get(seed.sale.id);
    final updatedFrozen = await isar.produtoLocals.get(seed.frozen.id);
    final parcelas = await isar.parcelaLocals
        .filter()
        .vendaLocalIdEqualTo(seed.sale.id)
        .findAll();
    final mutations = await isar.syncMutationLocals
        .filter()
        .entityEqualTo('venda_cancel')
        .findAll();

    expect(updatedSale!.status, 'cancelada');
    expect(updatedSale.canceladaEm, isNotNull);
    expect(updatedSale.motivoCancelamento, 'Cliente desistiu');
    expect(updatedFrozen!.quantidadeEstoque, 3);
    expect(parcelas.single.status, 'cancelada');
    expect(mutations, hasLength(1));
  });
}
