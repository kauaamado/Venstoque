import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:uuid/uuid.dart';

import '../models/cliente_model.dart';
import '../models/item_venda_model.dart';
import '../models/local/cliente_model.dart';
import '../models/local/item_venda_model.dart';
import '../models/local/parcela_model.dart';
import '../models/local/produto_model.dart';
import '../models/local/troca_venda_model.dart';
import '../models/local/venda_model.dart';
import '../models/parcela_model.dart';
import '../models/produto_model.dart';
import '../models/venda_model.dart';
import '../models/local/sync_state_model.dart';
import '../services/sync_mutation_queue.dart';
import '../utils/exchange_calculator.dart';
import '../utils/money_cents.dart';

class SaleExchangeItemInput {
  const SaleExchangeItemInput({
    required this.produtoLocalId,
    required this.quantidade,
    this.condicao = 'bom_estado',
    this.precoUnitario,
  });

  final String produtoLocalId;
  final int quantidade;
  final String condicao;
  final double? precoUnitario;
}

class SaleProvider with ChangeNotifier {
  SaleProvider(this._isar, {required String empresaId})
      : _empresaId = empresaId.trim() {
    if (_empresaId.isEmpty) {
      throw ArgumentError.value(
        empresaId,
        'empresaId',
        'O identificador da empresa não pode ser vazio.',
      );
    }

    _subscriptions = [
      _isar.vendaLocals.watchLazy(fireImmediately: true).listen(
            (_) => unawaited(_refreshFromWatcher()),
            onError: _handleWatcherError,
          ),
      _isar.itemVendaLocals.watchLazy().listen(
            (_) => unawaited(_refreshFromWatcher()),
            onError: _handleWatcherError,
          ),
      _isar.parcelaLocals.watchLazy().listen(
            (_) => unawaited(_refreshFromWatcher()),
            onError: _handleWatcherError,
          ),
      _isar.clienteLocals.watchLazy().listen(
            (_) => unawaited(_refreshFromWatcher()),
            onError: _handleWatcherError,
          ),
      _isar.produtoLocals.watchLazy().listen(
            (_) => unawaited(_refreshFromWatcher()),
            onError: _handleWatcherError,
          ),
    ];
  }

  final Isar _isar;
  final String _empresaId;
  late final List<StreamSubscription<void>> _subscriptions;

  ClienteModel? _selectedCustomer;
  final List<ItemVendaModel> _cart = [];
  String _paymentType = 'a_vista';
  bool _isLoading = false;
  bool _isLoadingHistory = false;
  bool _isDisposed = false;
  bool _refreshInProgress = false;
  bool _refreshRequested = false;
  String? _errorMessage;
  List<_SaleSnapshot> _snapshots = [];
  List<VendaModel> _sales = [];
  List<Map<String, dynamic>> _salesHistory = [];
  List<Map<String, dynamic>> _receivables = [];
  List<Map<String, dynamic>> _customerHistory = [];
  Map<String, Map<String, dynamic>> _customerInsightsCache = {};

  ClienteModel? get selectedCustomer => _selectedCustomer;
  List<ItemVendaModel> get cart => List.unmodifiable(_cart);
  String get paymentType => _paymentType;
  bool get isLoading => _isLoading;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get errorMessage => _errorMessage;
  List<VendaModel> get sales => List.unmodifiable(_sales);
  List<Map<String, dynamic>> get salesHistory =>
      List.unmodifiable(_salesHistory);
  List<Map<String, dynamic>> get receivables => List.unmodifiable(_receivables);
  List<Map<String, dynamic>> get customerHistory =>
      List.unmodifiable(_customerHistory);

  MoneyCents get totalCents => _cart.fold(
        MoneyCents.zero,
        (sum, item) => sum + item.subtotalCents,
      );

  double get total => totalCents.toDouble();

  void setCustomer(ClienteModel customer) {
    _selectedCustomer = customer;
    _notifyListeners();
  }

  void setPaymentType(String type) {
    _paymentType = type;
    _notifyListeners();
  }

  void addToCart(ProdutoModel product, int quantity) {
    final localId = _requiredLocalId(product.localId, 'produtoLocalId');
    if (quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'A quantidade deve ser maior que zero.',
      );
    }

    final productId = localId.toString();
    final existingIndex = _cart.indexWhere(
      (item) => item.produtoId == productId,
    );
    if (existingIndex >= 0) {
      _cart[existingIndex].quantidade += quantity;
    } else {
      _cart.add(
        ItemVendaModel(
          produtoId: productId,
          produtoNome: product.nome,
          quantidade: quantity,
          precoUnitario: product.valorVenda,
          custoUnitario: product.precoCusto,
        ),
      );
    }
    _notifyListeners();
  }

  void removeFromCart(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart.removeAt(index);
    _notifyListeners();
  }

  void clear() {
    _selectedCustomer = null;
    _cart.clear();
    _paymentType = 'a_vista';
    _notifyListeners();
  }

  Future<void> loadSales() async {
    _setLoading(true);
    try {
      await _refreshSales();
      _errorMessage = null;
    } catch (error, stackTrace) {
      _recordError('Erro ao carregar vendas locais', error, stackTrace);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> finalizeSale(
    List<ParcelaModel>? installments, {
    double? valorBruto,
    double desconto = 0,
    double taxaMeioPagamento = 0,
    DateTime? dataPrevistaRepasse,
    int? regraVersao,
    bool allowNegativeStock = false,
  }) async {
    final customer = _selectedCustomer;
    if (customer == null || _cart.isEmpty) {
      throw StateError('Selecione um cliente e adicione produtos à venda.');
    }

    final customerId = _requiredLocalId(customer.localId, 'clienteLocalId');
    final items = List<ItemVendaModel>.from(_cart);
    final itemsGrossCents = totalCents;
    final grossCents = valorBruto == null
        ? itemsGrossCents
        : MoneyCents.fromDouble(valorBruto);
    final discountCents = MoneyCents.fromDouble(desconto);
    final saleTotalCents = MoneyCents(
      (grossCents.cents - discountCents.cents).clamp(0, grossCents.cents),
    );
    final feeCents = MoneyCents.fromDouble(taxaMeioPagamento);
    final netPayoutCents = saleTotalCents - feeCents;
    final paymentType = _paymentType;
    final saleDate = DateTime.now();

    _setLoading(true);
    try {
      await _isar.writeTxn(() async {
        final localCustomer = await _isar.clienteLocals.get(customerId);
        if (localCustomer == null ||
            (localCustomer.empresaId != null &&
                localCustomer.empresaId != _empresaId)) {
          throw StateError('Cliente local não encontrado para esta empresa.');
        }

        final sale = VendaLocal()
          ..supabaseId = null
          ..empresaId = _empresaId
          ..clienteLocalId = localCustomer.id.toString()
          ..syncOperationId = const Uuid().v4()
          ..syncPending = true
          ..dataVenda = saleDate
          ..valorTotal = saleTotalCents.toDouble()
          ..valorBruto = grossCents.toDouble()
          ..valorEntrada =
              paymentType == 'a_vista' ? saleTotalCents.toDouble() : 0
          ..desconto = discountCents.toDouble()
          ..taxaMeioPagamento = feeCents.toDouble()
          ..valorLiquidoRepasse = netPayoutCents.toDouble()
          ..dataPrevistaRepasse = dataPrevistaRepasse
          ..regraVersao = regraVersao
          ..tipoPagamento = paymentType
          ..observacoes = '';
        sale.cliente.value = localCustomer;
        await _isar.vendaLocals.put(sale);
        await sale.cliente.save();
        await _isar.syncMutationLocals.put(
          SyncMutationLocal()
            ..tenantId = _empresaId
            ..operationId = sale.syncOperationId!
            ..entity = 'venda_graph'
            ..operation = 'create_graph'
            ..localId = sale.id
            ..payloadJson = '{}',
        );

        for (final cartItem in items) {
          final productId = _requiredLocalId(
            cartItem.produtoId,
            'produtoLocalId',
          );
          final product = await _isar.produtoLocals.get(productId);
          if (product == null ||
              product.empresaId != _empresaId ||
              !product.ativo) {
            throw StateError('Produto local indisponível para esta empresa.');
          }
          if (!allowNegativeStock &&
              product.quantidadeEstoque < cartItem.quantidade) {
            throw StateError('Estoque insuficiente para ${product.nome}.');
          }

          final frozenCost =
              MoneyCents.fromDouble(product.precoCusto).toDouble();
          product
            ..quantidadeEstoque -= cartItem.quantidade
            ..syncRevision = product.syncRevision + 1
            ..syncPending = product.supabaseId == null;
          await _isar.produtoLocals.put(product);

          final item = ItemVendaLocal()
            ..supabaseId = null
            ..empresaId = _empresaId
            ..vendaLocalId = sale.id
            ..produtoLocalId = product.id
            ..quantidade = cartItem.quantidade
            ..precoUnitario =
                MoneyCents.fromDouble(cartItem.precoUnitario).toDouble()
            ..custoUnitario = frozenCost
            ..custoUnitarioSnapshot = frozenCost;
          item
            ..venda.value = sale
            ..produto.value = product;
          await _isar.itemVendaLocals.put(item);
          await item.venda.save();
          await item.produto.save();
        }

        for (final installment in installments ?? const <ParcelaModel>[]) {
          final localInstallment = ParcelaLocal()
            ..supabaseId = null
            ..empresaId = _empresaId
            ..vendaLocalId = sale.id
            ..numeroParcela = installment.numeroParcela
            ..valor = installment.valor
            ..dataVencimento = installment.dataVencimento
            ..dataPagamento = installment.dataPagamento
            ..status = installment.status;
          localInstallment.venda.value = sale;
          await _isar.parcelaLocals.put(localInstallment);
          await localInstallment.venda.save();
        }
      });

      _selectedCustomer = null;
      _cart.clear();
      _paymentType = 'a_vista';
      await _refreshSales();
      _errorMessage = null;
    } catch (error, stackTrace) {
      _recordError('Erro ao registrar venda local', error, stackTrace);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<List<Map<String, dynamic>>> getSalesHistory() async {
    await _refreshSales();
    return salesHistory;
  }

  Future<List<Map<String, dynamic>>> getReceivables() async {
    await _refreshSales();
    return receivables;
  }

  Map<String, dynamic>? getCachedInsights(String customerId) {
    return _customerInsightsCache[customerId];
  }

  Future<Map<String, dynamic>> getCustomerInsights(String customerId) async {
    _requiredLocalId(customerId, 'clienteLocalId');
    await _refreshSales();
    return _customerInsightsCache[customerId] ?? _emptyInsights();
  }

  Future<void> loadCustomerHistory(String customerId, int days) async {
    final customerIdValue = _requiredLocalId(customerId, 'clienteLocalId');
    _isLoadingHistory = true;
    _notifyListeners();
    try {
      await _refreshSales();
      final cutoff = DateTime.now().subtract(Duration(days: days));
      _customerHistory = _snapshots
          .where(
            (snapshot) =>
                snapshot.customer?.id == customerIdValue &&
                !snapshot.sale.dataVenda.isBefore(cutoff),
          )
          .map(_customerHistoryMap)
          .toList()
        ..sort(
          (first, second) => DateTime.parse(second['data'].toString())
              .compareTo(DateTime.parse(first['data'].toString())),
        );
    } finally {
      _isLoadingHistory = false;
      _notifyListeners();
    }
  }

  Future<void> markParcelAsPaid(String installmentId) async {
    final localId = _requiredLocalId(installmentId, 'parcelaLocalId');
    await _isar.writeTxn(() async {
      final installment = await _isar.parcelaLocals.get(localId);
      if (installment == null || installment.empresaId != _empresaId) {
        throw StateError('Parcela local não encontrada.');
      }
      installment
        ..status = 'pago'
        ..dataPagamento = DateTime.now()
        ..syncRevision = installment.syncRevision + 1
        ..syncPending = installment.supabaseId != null;
      await _isar.parcelaLocals.put(installment);
      await _queueInstallmentMutation(installment);
    });
    await _refreshSales();
  }

  Future<ExchangeSummary?> registerSaleExchange({
    required String saleLocalId,
    required List<SaleExchangeItemInput> returnedItems,
    required List<SaleExchangeItemInput> newItems,
    required String tipoAcerto,
    String? formaPagamentoAcerto,
    required String motivo,
    String? operationId,
    bool allowNegativeStock = false,
  }) async {
    final reason = motivo.trim();
    if (reason.isEmpty) {
      throw ArgumentError.value(
          motivo, 'motivo', 'O motivo da troca é obrigatório.');
    }
    if (returnedItems.isEmpty && newItems.isEmpty) {
      throw ArgumentError('Informe ao menos um item devolvido ou substituto.');
    }
    final localSaleId = _requiredLocalId(saleLocalId, 'saleLocalId');
    final opId = (operationId == null || operationId.trim().isEmpty)
        ? const Uuid().v4()
        : operationId.trim();

    ExchangeSummary? summary;
    _setLoading(true);
    try {
      await _isar.writeTxn(() async {
        final existingTroca = await _isar.trocaVendaLocals
            .filter()
            .empresaIdEqualTo(_empresaId)
            .idempotencyKeyEqualTo(opId)
            .findFirst();
        if (existingTroca != null) {
          return;
        }

        final sale = await _isar.vendaLocals.get(localSaleId);
        if (sale == null || sale.empresaId != _empresaId) {
          throw StateError('Venda local não encontrada para esta empresa.');
        }
        if (sale.status == 'cancelada') {
          throw StateError(
              'Não é possível trocar itens de uma venda cancelada.');
        }

        final saleItems = await _isar.itemVendaLocals
            .filter()
            .empresaIdEqualTo(_empresaId)
            .vendaLocalIdEqualTo(sale.id)
            .findAll();
        final saleItemsByProduct = <int, ItemVendaLocal>{
          for (final item in saleItems)
            if (item.produtoLocalId != null) item.produtoLocalId!: item,
        };

        final previousTrocas = await _isar.trocaVendaLocals
            .filter()
            .empresaIdEqualTo(_empresaId)
            .vendaLocalIdEqualTo(sale.id)
            .findAll();
        final alreadyReturnedByProduct = <String, int>{};
        for (final prev in previousTrocas) {
          final decoded = jsonDecode(prev.itensJson);
          if (decoded is! List) continue;
          for (final raw in decoded) {
            if (raw is! Map) continue;
            if (raw['tipo'] == 'devolvido' && raw['produto_local_id'] != null) {
              final pid = raw['produto_local_id'].toString();
              alreadyReturnedByProduct[pid] =
                  (alreadyReturnedByProduct[pid] ?? 0) +
                      ((raw['quantidade'] as num?)?.toInt() ?? 0);
            }
          }
        }

        final returnedLines = <ExchangeLine>[];
        final returnedProducts = <int, ProdutoLocal>{};
        final returnedPayload = <Map<String, dynamic>>[];
        final storedItemsJson = <Map<String, dynamic>>[];

        for (final input in returnedItems) {
          final prodLocalId =
              _requiredLocalId(input.produtoLocalId, 'produtoLocalId');
          final soldItem = saleItemsByProduct[prodLocalId];
          if (soldItem == null) {
            throw StateError('Item devolvido não pertence à venda.');
          }
          final product = await _isar.produtoLocals.get(prodLocalId);
          if (product == null || product.empresaId != _empresaId) {
            throw StateError('Produto devolvido não encontrado.');
          }
          final maxReturnable = soldItem.quantidade -
              (alreadyReturnedByProduct[prodLocalId.toString()] ?? 0);
          final unitPriceCents = MoneyCents.fromDouble(soldItem.precoUnitario);
          final unitCostCents = MoneyCents.fromDouble(
            soldItem.custoUnitarioSnapshot ?? soldItem.custoUnitario,
          );
          returnedLines.add(
            ExchangeLine(
              produtoId: prodLocalId.toString(),
              quantidade: input.quantidade,
              valorUnitarioCents: unitPriceCents,
              custoUnitarioSnapshotCents: unitCostCents,
              condicao: input.condicao,
              maxReturnableQuantity: maxReturnable,
            ),
          );
          returnedProducts[prodLocalId] = product;
          returnedPayload.add(<String, dynamic>{
            'produto_local_id': prodLocalId,
            'produto_id': product.supabaseId,
            'quantidade': input.quantidade,
            'condicao': input.condicao,
          });
          storedItemsJson.add(<String, dynamic>{
            'tipo': 'devolvido',
            'produto_local_id': prodLocalId,
            'produto_id': product.supabaseId,
            'produto_nome': product.nome,
            'quantidade': input.quantidade,
            'valor_unitario': unitPriceCents.toDouble(),
            'custo_unitario_snapshot': unitCostCents.toDouble(),
            'condicao': input.condicao,
          });
        }

        final newLines = <ExchangeLine>[];
        final newProducts = <int, ProdutoLocal>{};
        final newPayload = <Map<String, dynamic>>[];

        for (final input in newItems) {
          final prodLocalId =
              _requiredLocalId(input.produtoLocalId, 'produtoLocalId');
          final product = await _isar.produtoLocals.get(prodLocalId);
          if (product == null ||
              product.empresaId != _empresaId ||
              !product.ativo) {
            throw StateError('Produto substituto indisponível.');
          }
          if (!allowNegativeStock &&
              product.quantidadeEstoque < input.quantidade) {
            throw StateError('Estoque insuficiente para ${product.nome}.');
          }
          final unitPriceCents = MoneyCents.fromDouble(
            input.precoUnitario ?? product.valorVenda,
          );
          final unitCostCents = MoneyCents.fromDouble(product.precoCusto);
          newLines.add(
            ExchangeLine(
              produtoId: prodLocalId.toString(),
              quantidade: input.quantidade,
              valorUnitarioCents: unitPriceCents,
              custoUnitarioSnapshotCents: unitCostCents,
            ),
          );
          newProducts[prodLocalId] = product;
          newPayload.add(<String, dynamic>{
            'produto_local_id': prodLocalId,
            'produto_id': product.supabaseId,
            'quantidade': input.quantidade,
            'preco_unitario': unitPriceCents.toDouble(),
          });
          storedItemsJson.add(<String, dynamic>{
            'tipo': 'novo',
            'produto_local_id': prodLocalId,
            'produto_id': product.supabaseId,
            'produto_nome': product.nome,
            'quantidade': input.quantidade,
            'valor_unitario': unitPriceCents.toDouble(),
            'custo_unitario_snapshot': unitCostCents.toDouble(),
            'condicao': 'bom_estado',
          });
        }

        final saleInstallments = await _isar.parcelaLocals
            .filter()
            .empresaIdEqualTo(_empresaId)
            .vendaLocalIdEqualTo(sale.id)
            .findAll();
        final openInstallments = saleInstallments
            .where((p) => p.status == 'pendente')
            .map(
              (p) => OpenInstallment(
                id: p.id.toString(),
                numeroParcela: p.numeroParcela,
                valorCents: MoneyCents.fromDouble(p.valor),
              ),
            )
            .toList();

        summary = ExchangeCalculator.evaluate(
          returnedItems: returnedLines,
          newItems: newLines,
          openInstallments: openInstallments,
          negativePreference: tipoAcerto,
        );

        // Atualiza estoques (bom estado retorna; avaria não volta ao vendável)
        for (final line in returnedLines) {
          if (line.condicao != 'bom_estado') continue;
          final pid = int.parse(line.produtoId);
          final product = returnedProducts[pid]!;
          product
            ..quantidadeEstoque += line.quantidade
            ..syncRevision = product.syncRevision + 1;
          await _isar.produtoLocals.put(product);
        }
        for (final line in newLines) {
          final pid = int.parse(line.produtoId);
          final product = newProducts[pid]!;
          product
            ..quantidadeEstoque -= line.quantidade
            ..syncRevision = product.syncRevision + 1;
          await _isar.produtoLocals.put(product);
        }

        // Acerto financeiro
        final now = DateTime.now();
        if (summary!.differenceCents.cents > 0 &&
            tipoAcerto == 'nova_parcela') {
          final maxNum = saleInstallments.fold<int>(
            0,
            (maxVal, p) => p.numeroParcela > maxVal ? p.numeroParcela : maxVal,
          );
          final due = DateTime(now.year, now.month, now.day)
              .add(const Duration(days: 30));
          final novaParcela = ParcelaLocal()
            ..empresaId = _empresaId
            ..vendaLocalId = sale.id
            ..numeroParcela = maxNum + 1
            ..valor = summary!.differenceCents.toDouble()
            ..dataVencimento = due
            ..status = 'pendente';
          novaParcela.venda.value = sale;
          await _isar.parcelaLocals.put(novaParcela);
          await novaParcela.venda.save();
        } else if (summary!.differenceCents.cents < 0 &&
            tipoAcerto == 'abatimento_parcelas') {
          final byId = {for (final p in saleInstallments) p.id.toString(): p};
          for (final abatement in summary!.installmentAbatements) {
            final target = byId[abatement.installmentId];
            if (target == null) continue;
            if (abatement.remainingCents.cents == 0) {
              target
                ..valor = 0
                ..status = 'pago'
                ..dataPagamento = DateTime(now.year, now.month, now.day)
                ..syncRevision = target.syncRevision + 1;
            } else {
              target
                ..valor = abatement.remainingCents.toDouble()
                ..syncRevision = target.syncRevision + 1;
            }
            await _isar.parcelaLocals.put(target);
          }
        }

        sale
          ..status = 'com_troca'
          ..editadaEm = now
          ..syncRevision = sale.syncRevision + 1;
        await _isar.vendaLocals.put(sale);

        final troca = TrocaVendaLocal()
          ..empresaId = _empresaId
          ..vendaLocalId = sale.id
          ..idempotencyKey = opId
          ..valorDevolvido = summary!.returnedTotalCents.toDouble()
          ..valorNovo = summary!.newTotalCents.toDouble()
          ..diferenca = summary!.differenceCents.toDouble()
          ..tipoAcerto = tipoAcerto
          ..formaPagamentoAcerto = formaPagamentoAcerto
          ..motivo = reason
          ..itensJson = jsonEncode(storedItemsJson)
          ..createdAt = now
          ..syncPending = true;
        await _isar.trocaVendaLocals.put(troca);

        await SyncMutationQueue.queueSaleExchange(
          isar: _isar,
          tenantId: _empresaId,
          operationId: opId,
          saleLocalId: sale.id,
          saleRemoteId: sale.supabaseId,
          returnedItems: returnedPayload,
          newItems: newPayload,
          tipoAcerto: tipoAcerto,
          formaPagamentoAcerto: formaPagamentoAcerto,
          motivo: reason,
        );
      });

      await _refreshSales();
      _errorMessage = null;
      return summary;
    } catch (error, stackTrace) {
      _recordError('Erro ao registrar troca de venda', error, stackTrace);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> editSaleMetadata({
    required String saleLocalId,
    String? clienteLocalId,
    String? tipoPagamento,
    String? observacoes,
    required String motivo,
    String? operationId,
  }) async {
    final reason = motivo.trim();
    if (reason.isEmpty) {
      throw ArgumentError.value(
          motivo, 'motivo', 'O motivo da edição é obrigatório.');
    }
    final localSaleId = _requiredLocalId(saleLocalId, 'saleLocalId');
    final opId = (operationId == null || operationId.trim().isEmpty)
        ? const Uuid().v4()
        : operationId.trim();

    _setLoading(true);
    try {
      await _isar.writeTxn(() async {
        final sale = await _isar.vendaLocals.get(localSaleId);
        if (sale == null || sale.empresaId != _empresaId) {
          throw StateError('Venda local não encontrada para esta empresa.');
        }
        if (sale.status == 'cancelada') {
          throw StateError('Não é possível editar uma venda cancelada.');
        }

        int? nextClienteLocalId;
        String? nextClienteRemoteId;
        if (clienteLocalId != null && clienteLocalId.trim().isNotEmpty) {
          nextClienteLocalId =
              _requiredLocalId(clienteLocalId, 'clienteLocalId');
          final customer = await _isar.clienteLocals.get(nextClienteLocalId);
          if (customer == null || customer.empresaId != _empresaId) {
            throw StateError('Cliente local não encontrado.');
          }
          nextClienteRemoteId = customer.supabaseId;
          sale
            ..clienteLocalId = customer.id.toString()
            ..cliente.value = customer;
        }
        if (tipoPagamento != null && tipoPagamento.trim().isNotEmpty) {
          sale.tipoPagamento = tipoPagamento.trim();
        }
        if (observacoes != null) {
          sale.observacoes = observacoes;
        }
        sale
          ..editadaEm = DateTime.now()
          ..syncRevision = sale.syncRevision + 1;

        await _isar.vendaLocals.put(sale);
        if (nextClienteLocalId != null) {
          await sale.cliente.save();
        }

        await SyncMutationQueue.queueSaleMetadataEdit(
          isar: _isar,
          tenantId: _empresaId,
          operationId: opId,
          saleLocalId: sale.id,
          saleRemoteId: sale.supabaseId,
          clienteLocalId: nextClienteLocalId,
          clienteRemoteId: nextClienteRemoteId,
          tipoPagamento: tipoPagamento,
          observacoes: observacoes,
          motivo: reason,
        );
      });

      await _refreshSales();
      _errorMessage = null;
    } catch (error, stackTrace) {
      _recordError('Erro ao editar metadados da venda', error, stackTrace);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancelSale({
    required String saleLocalId,
    required String motivo,
    String? operationId,
  }) async {
    final reason = motivo.trim();
    if (reason.isEmpty) {
      throw ArgumentError.value(
        motivo,
        'motivo',
        'O motivo do cancelamento é obrigatório.',
      );
    }
    final localSaleId = _requiredLocalId(saleLocalId, 'saleLocalId');
    final opId = (operationId == null || operationId.trim().isEmpty)
        ? const Uuid().v4()
        : operationId.trim();

    _setLoading(true);
    try {
      await _isar.writeTxn(() async {
        final sale = await _isar.vendaLocals.get(localSaleId);
        if (sale == null || sale.empresaId != _empresaId) {
          throw StateError('Venda local não encontrada para esta empresa.');
        }
        if (sale.status == 'cancelada') {
          return; // replay idempotente
        }

        final items = await _isar.itemVendaLocals
            .filter()
            .empresaIdEqualTo(_empresaId)
            .vendaLocalIdEqualTo(sale.id)
            .findAll();
        for (final item in items) {
          final prodId = item.produtoLocalId;
          if (prodId == null) continue;
          final product = await _isar.produtoLocals.get(prodId);
          if (product == null || product.empresaId != _empresaId) continue;
          product
            ..quantidadeEstoque += item.quantidade
            ..syncRevision = product.syncRevision + 1;
          await _isar.produtoLocals.put(product);
        }

        final parcelas = await _isar.parcelaLocals
            .filter()
            .empresaIdEqualTo(_empresaId)
            .vendaLocalIdEqualTo(sale.id)
            .findAll();
        for (final parcela in parcelas) {
          if (parcela.status != 'pendente') continue;
          parcela
            ..status = 'cancelada'
            ..syncRevision = parcela.syncRevision + 1;
          await _isar.parcelaLocals.put(parcela);
        }

        sale
          ..status = 'cancelada'
          ..canceladaEm = DateTime.now()
          ..motivoCancelamento = reason
          ..syncRevision = sale.syncRevision + 1;
        await _isar.vendaLocals.put(sale);

        await SyncMutationQueue.queueSaleCancel(
          isar: _isar,
          tenantId: _empresaId,
          operationId: opId,
          saleLocalId: sale.id,
          saleRemoteId: sale.supabaseId,
          motivo: reason,
        );
      });

      await _refreshSales();
      _errorMessage = null;
    } catch (error, stackTrace) {
      _recordError('Erro ao cancelar venda', error, stackTrace);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> markAllParcelsAsPaid(String saleId) async {
    final localSaleId = _requiredLocalId(saleId, 'vendaLocalId');
    final installments = await _isar.parcelaLocals
        .filter()
        .venda((query) => query.idEqualTo(localSaleId))
        .findAll();
    final paymentDate = DateTime.now();
    await _isar.writeTxn(() async {
      for (final installment in installments) {
        if (installment.empresaId != _empresaId) continue;
        installment
          ..status = 'pago'
          ..dataPagamento = paymentDate
          ..syncRevision = installment.syncRevision + 1
          ..syncPending = installment.supabaseId != null;
        await _isar.parcelaLocals.put(installment);
        await _queueInstallmentMutation(installment);
      }
    });
    await _refreshSales();
  }

  Future<void> payPartialParcel(String installmentId, double remaining) async {
    if (remaining <= 0) {
      await markParcelAsPaid(installmentId);
      return;
    }
    final localId = _requiredLocalId(installmentId, 'parcelaLocalId');
    await _isar.writeTxn(() async {
      final installment = await _isar.parcelaLocals.get(localId);
      if (installment == null || installment.empresaId != _empresaId) {
        throw StateError('Parcela local não encontrada.');
      }
      installment
        ..valor = remaining
        ..syncRevision = installment.syncRevision + 1
        ..syncPending = installment.supabaseId != null;
      await _isar.parcelaLocals.put(installment);
      await _queueInstallmentMutation(installment);
    });
    await _refreshSales();
  }

  Future<void> _queueInstallmentMutation(ParcelaLocal installment) async {
    if (installment.supabaseId == null) return;
    final existing = await _isar.syncMutationLocals
        .filter()
        .tenantIdEqualTo(_empresaId)
        .entityEqualTo('parcelas')
        .localIdEqualTo(installment.id)
        .stateEqualTo('queued')
        .findFirst();
    final mutation = existing ?? SyncMutationLocal()
      ..tenantId = _empresaId
      ..operationId = const Uuid().v4()
      ..entity = 'parcelas'
      ..operation = 'update'
      ..localId = installment.id
      ..remoteId = installment.supabaseId;
    mutation
      ..baseRowVersion =
          installment.rowVersion == 0 ? null : installment.rowVersion
      ..payloadJson = jsonEncode(<String, dynamic>{
        'valor': installment.valor,
        'data_vencimento': installment.dataVencimento.toIso8601String(),
        'data_pagamento': installment.dataPagamento?.toIso8601String(),
        'status': installment.status,
      });
    await _isar.syncMutationLocals.put(mutation);
  }

  Future<void> _refreshFromWatcher() async {
    if (_refreshInProgress) {
      _refreshRequested = true;
      return;
    }
    _refreshInProgress = true;
    try {
      do {
        _refreshRequested = false;
        await _refreshSales();
        _errorMessage = null;
        _notifyListeners();
      } while (_refreshRequested && !_isDisposed);
    } catch (error, stackTrace) {
      _recordError('Erro ao observar vendas locais', error, stackTrace);
      _notifyListeners();
    } finally {
      _refreshInProgress = false;
    }
  }

  Future<void> _refreshSales() async {
    final localSales = await _isar.vendaLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .sortByDataVendaDesc()
        .findAll();
    final customers = await _isar.clienteLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .findAll();
    final products = await _isar.produtoLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .findAll();
    final allItems = await _isar.itemVendaLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .findAll();
    final allInstallments = await _isar.parcelaLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .sortByNumeroParcela()
        .findAll();
    final customersById = {for (final item in customers) item.id: item};
    final productsById = {for (final item in products) item.id: item};
    final saleIds = {for (final sale in localSales) sale.id};
    final itemsBySale = <int, List<ItemVendaLocal>>{};
    for (final item in allItems) {
      final saleId = item.vendaLocalId;
      if (saleId != null) {
        itemsBySale.putIfAbsent(saleId, () => []).add(item);
      }
    }
    final installmentsBySale = <int, List<ParcelaLocal>>{};
    for (final installment in allInstallments) {
      final saleId = installment.vendaLocalId;
      if (saleId != null) {
        installmentsBySale.putIfAbsent(saleId, () => []).add(installment);
      }
    }
    // Registros antigos só ligados pelo IsarLink (sem vendaLocalId) são
    // resolvidos em lote, uma vez, em vez de uma consulta por venda.
    final orphanItems =
        await _isar.itemVendaLocals.filter().vendaLocalIdIsNull().findAll();
    for (final item in orphanItems) {
      await item.venda.load();
      final saleId = item.venda.value?.id;
      if (saleId != null && saleIds.contains(saleId)) {
        itemsBySale.putIfAbsent(saleId, () => []).add(item);
      }
    }
    final orphanInstallments =
        await _isar.parcelaLocals.filter().vendaLocalIdIsNull().findAll();
    for (final installment in orphanInstallments) {
      await installment.venda.load();
      final saleId = installment.venda.value?.id;
      if (saleId != null && saleIds.contains(saleId)) {
        installmentsBySale.putIfAbsent(saleId, () => []).add(installment);
      }
    }
    for (final installments in installmentsBySale.values) {
      installments.sort((a, b) => a.numeroParcela.compareTo(b.numeroParcela));
    }
    final snapshots = <_SaleSnapshot>[];

    for (final sale in localSales) {
      ClienteLocal? customer = sale.clienteLocalId == null
          ? null
          : customersById[int.tryParse(sale.clienteLocalId!)];
      customer ??= await _loadCustomerFallback(sale);
      final items = itemsBySale[sale.id] ?? const <ItemVendaLocal>[];
      final itemSnapshots = <_ItemSnapshot>[];
      for (final item in items) {
        ProdutoLocal? product = item.produtoLocalId == null
            ? null
            : productsById[item.produtoLocalId];
        if (product == null) {
          await item.produto.load();
          product = item.produto.value;
        }
        itemSnapshots.add(_ItemSnapshot(item, product));
      }
      final installments =
          installmentsBySale[sale.id] ?? const <ParcelaLocal>[];
      snapshots.add(
        _SaleSnapshot(
          sale,
          customer,
          itemSnapshots,
          installments,
        ),
      );
    }

    if (_isDisposed) return;
    _snapshots = snapshots;
    _sales = snapshots.map(_saleModel).toList();
    final now = DateTime.now();
    final offlineCutoff = DateTime(now.year - 1, now.month, now.day);
    _salesHistory = snapshots
        .where((snapshot) => !snapshot.sale.dataVenda.isBefore(offlineCutoff))
        .map(_saleHistoryMap)
        .toList();
    _receivables = snapshots
        .where((snapshot) => snapshot.sale.status != 'cancelada')
        .expand(_receivableMaps)
        .where((installment) =>
            installment['status'] != 'pago' &&
            installment['status'] != 'cancelada')
        .toList();
    _customerInsightsCache = _buildCustomerInsights(snapshots);
  }

  Future<ClienteLocal?> _loadCustomerFallback(VendaLocal sale) async {
    await sale.cliente.load();
    return sale.cliente.value;
  }

  VendaModel _saleModel(_SaleSnapshot snapshot) {
    final pending = snapshot.installments.any(
      (installment) => installment.status == 'pendente',
    );
    final resolvedStatus = snapshot.sale.status == 'cancelada' ||
            snapshot.sale.status == 'com_troca'
        ? snapshot.sale.status
        : (pending ? 'pendente' : 'pago');
    return VendaModel(
      localId: snapshot.sale.id.toString(),
      id: snapshot.sale.supabaseId,
      clienteId: snapshot.customer?.id.toString() ?? '',
      clienteNome: snapshot.customer?.nome,
      dataVenda: snapshot.sale.dataVenda,
      valorTotal: snapshot.sale.valorTotal,
      valorBruto: snapshot.sale.valorBruto,
      valorEntrada: snapshot.sale.valorEntrada,
      desconto: snapshot.sale.desconto,
      taxaMeioPagamento: snapshot.sale.taxaMeioPagamento,
      valorLiquidoRepasse: snapshot.sale.valorLiquidoRepasse,
      dataPrevistaRepasse: snapshot.sale.dataPrevistaRepasse,
      regraVersao: snapshot.sale.regraVersao,
      tipoPagamento: snapshot.sale.tipoPagamento,
      observacoes: snapshot.sale.observacoes,
      status: resolvedStatus,
      editadaEm: snapshot.sale.editadaEm,
      canceladaEm: snapshot.sale.canceladaEm,
      motivoCancelamento: snapshot.sale.motivoCancelamento,
      legacyId: snapshot.sale.legacyId,
    );
  }

  Map<String, dynamic> _saleHistoryMap(_SaleSnapshot snapshot) {
    return {
      'local_id': snapshot.sale.id.toString(),
      'id': snapshot.sale.supabaseId,
      'data_venda': snapshot.sale.dataVenda.toIso8601String(),
      'valor_total': snapshot.sale.valorTotal,
      'tipo_pagamento': snapshot.sale.tipoPagamento,
      'observacoes': snapshot.sale.observacoes,
      'status': snapshot.sale.status,
      'editada_em': snapshot.sale.editadaEm?.toIso8601String(),
      'cancelada_em': snapshot.sale.canceladaEm?.toIso8601String(),
      'motivo_cancelamento': snapshot.sale.motivoCancelamento,
      'legacy_id': snapshot.sale.legacyId,
      'clientes': {
        'local_id': snapshot.customer?.id.toString(),
        'nome': snapshot.customer?.nome ?? 'Cliente não informado',
        'celular': snapshot.customer?.celular ?? '',
      },
      'itens_venda': snapshot.items.map(_itemMap).toList(),
      'parcelas': snapshot.installments.map(_installmentMap).toList(),
    };
  }

  Map<String, dynamic> _itemMap(_ItemSnapshot snapshot) {
    return {
      'local_id': snapshot.item.id.toString(),
      'id': snapshot.item.supabaseId,
      'quantidade': snapshot.item.quantidade,
      'preco_unitario': snapshot.item.precoUnitario,
      'custo_unitario': snapshot.item.custoUnitario,
      if (snapshot.item.custoUnitarioSnapshot != null)
        'custo_unitario_snapshot': snapshot.item.custoUnitarioSnapshot,
      'produtos': {
        'local_id': snapshot.product?.id.toString(),
        'nome': snapshot.product?.nome ?? 'Produto excluído',
        'categoria': snapshot.product?.categoria ?? '',
      },
    };
  }

  Map<String, dynamic> _installmentMap(ParcelaLocal installment) {
    return {
      'local_id': installment.id.toString(),
      'id': installment.supabaseId,
      'numero_parcela': installment.numeroParcela,
      'valor': installment.valor,
      'data_vencimento': installment.dataVencimento.toIso8601String(),
      'data_pagamento': installment.dataPagamento?.toIso8601String(),
      'status': installment.status,
    };
  }

  Iterable<Map<String, dynamic>> _receivableMaps(_SaleSnapshot snapshot) {
    final saleMap = _saleHistoryMap(snapshot);
    return snapshot.installments.map((installment) {
      return {
        ..._installmentMap(installment),
        'venda_id': snapshot.sale.id.toString(),
        'vendas': saleMap,
      };
    });
  }

  Map<String, Map<String, dynamic>> _buildCustomerInsights(
    List<_SaleSnapshot> snapshots,
  ) {
    final insights = <String, Map<String, dynamic>>{};
    final categoryCounts = <String, Map<String, int>>{};
    final paymentCounts = <String, Map<String, int>>{};
    final now = DateTime.now();

    for (final snapshot in snapshots) {
      final customerId = snapshot.customer?.id.toString();
      if (customerId == null) continue;
      final result = insights.putIfAbsent(customerId, _emptyInsights);
      result['totalComprado'] =
          (result['totalComprado'] as double) + snapshot.sale.valorTotal;

      final payments = paymentCounts.putIfAbsent(customerId, () => {});
      payments[snapshot.sale.tipoPagamento] =
          (payments[snapshot.sale.tipoPagamento] ?? 0) + 1;

      final categories = categoryCounts.putIfAbsent(customerId, () => {});
      for (final item in snapshot.items) {
        final category = item.product?.categoria ?? '';
        if (category.isNotEmpty) {
          categories[category] =
              (categories[category] ?? 0) + item.item.quantidade;
        }
      }

      for (final installment in snapshot.installments) {
        if (installment.status == 'pago') continue;
        result['totalPendente'] =
            (result['totalPendente'] as double) + installment.valor;
        if (installment.dataVencimento.isBefore(now)) {
          result['totalAtrasos'] = (result['totalAtrasos'] as int) + 1;
        }
      }
    }

    for (final entry in insights.entries) {
      entry.value['tipoMaisComprado'] =
          _mostFrequent(categoryCounts[entry.key]) ?? '-';
      entry.value['tipoPagamentoMaisUsado'] =
          _mostFrequent(paymentCounts[entry.key]) ?? '-';
    }
    return insights;
  }

  Map<String, dynamic> _customerHistoryMap(_SaleSnapshot snapshot) {
    final productNames = snapshot.items
        .map((item) => item.product?.nome ?? 'Produto excluído')
        .join(', ');
    return {
      'produto': productNames,
      'data': snapshot.sale.dataVenda.toIso8601String(),
      'valor': snapshot.sale.valorTotal,
      'tipo_pagamento': snapshot.sale.tipoPagamento,
      'numero_parcela': snapshot.installments.length,
    };
  }

  Map<String, dynamic> _emptyInsights() {
    return {
      'totalComprado': 0.0,
      'tipoMaisComprado': '-',
      'tipoPagamentoMaisUsado': '-',
      'totalPendente': 0.0,
      'totalAtrasos': 0,
    };
  }

  String? _mostFrequent(Map<String, int>? values) {
    if (values == null || values.isEmpty) return null;
    return values.entries.reduce((first, second) {
      return second.value > first.value ? second : first;
    }).key;
  }

  int _requiredLocalId(String? value, String name) {
    final localId = int.tryParse(value ?? '');
    if (localId == null || localId <= 0) {
      throw ArgumentError.value(value, name, 'Identificador local inválido.');
    }
    return localId;
  }

  void _setLoading(bool value) {
    if (_isDisposed || _isLoading == value) return;
    _isLoading = value;
    _notifyListeners();
  }

  void _recordError(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    if (_isDisposed) return;
    _errorMessage = message;
    debugPrint('$message: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  void _handleWatcherError(Object error, StackTrace stackTrace) {
    _recordError('Erro ao observar vendas locais', error, stackTrace);
    _notifyListeners();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}

class _SaleSnapshot {
  const _SaleSnapshot(
    this.sale,
    this.customer,
    this.items,
    this.installments,
  );

  final VendaLocal sale;
  final ClienteLocal? customer;
  final List<_ItemSnapshot> items;
  final List<ParcelaLocal> installments;
}

class _ItemSnapshot {
  const _ItemSnapshot(this.item, this.product);

  final ItemVendaLocal item;
  final ProdutoLocal? product;
}
