import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/cliente_model.dart';
import 'package:venstoque/models/item_venda_model.dart';
import 'package:venstoque/models/produto_model.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/providers/customer_provider.dart';
import 'package:venstoque/providers/sale_provider.dart';
import 'package:venstoque/providers/stock_provider.dart';
import 'package:venstoque/providers/sync_controller.dart';
import 'package:venstoque/screens/sales/new_sale_screen.dart';
import 'package:venstoque/services/sync_gateway.dart';
import 'package:venstoque/utils/money_cents.dart';

void main() {
  testWidgets(
      'mantém botão Continuar fixo e clicável sem rolar mesmo com 60 clientes na busca',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final customers = _FakeCustomerProvider(
      List.generate(
        60,
        (i) => ClienteModel(
          localId: 'c-$i',
          nome: 'Maria Cliente $i',
          celular: '11999990000',
          referencia: '',
          observacoes: '',
        ),
      ),
    );
    final stock = _FakeStockProvider([
      const ProdutoModel(
        localId: 'p-1',
        nome: 'Perfume Teste',
        categoria: 'Perfumes',
        fornecedor: 'Fornecedor A',
        precoCusto: 50,
        valorVenda: 100,
        quantidadeEstoque: 10,
      ),
    ]);
    final sales = _FakeSaleProvider();
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(() {
      customers.dispose();
      stock.dispose();
      sales.dispose();
      sync.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CustomerProvider>.value(value: customers),
          ChangeNotifierProvider<StockProvider>.value(value: stock),
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<SyncController>.value(value: sync),
        ],
        child: const MaterialApp(home: NewSaleScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Pesquisa por "Maria" retornando 60 clientes.
    await tester.enterText(find.byType(TextField), 'Maria');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    // Seleciona o primeiro cliente sem rolar a lista.
    await tester.tap(find.text('Maria Cliente 0'));
    await tester.pumpAndSettle();

    // O botão Continuar deve estar imediatamente visível e clicável no rodapé fixo.
    final continueButton = find.widgetWithText(FilledButton, 'Continuar');
    expect(continueButton, findsOneWidget);
    final buttonRect = tester.getRect(continueButton);
    expect(buttonRect.bottom, lessThanOrEqualTo(700));

    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.text('Adicionar Produto'), findsOneWidget);
  });
}

class _FakeCustomerProvider extends ChangeNotifier implements CustomerProvider {
  _FakeCustomerProvider(this._customers);

  final List<ClienteModel> _customers;

  @override
  bool get isLoading => false;

  @override
  List<ClienteModel> get customers => _customers;

  @override
  Future<void> loadCustomers() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStockProvider extends ChangeNotifier implements StockProvider {
  _FakeStockProvider(this._products);

  final List<ProdutoModel> _products;

  @override
  bool get isLoading => false;

  @override
  List<ProdutoModel> get products => _products;

  @override
  Future<void> loadProducts() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSaleProvider extends ChangeNotifier implements SaleProvider {
  ClienteModel? _selectedCustomer;
  final List<ItemVendaModel> _cart = [];
  String _paymentType = 'a_vista';

  @override
  ClienteModel? get selectedCustomer => _selectedCustomer;

  @override
  List<ItemVendaModel> get cart => List.unmodifiable(_cart);

  @override
  String get paymentType => _paymentType;

  @override
  MoneyCents get totalCents => _cart.fold<MoneyCents>(
        MoneyCents.zero,
        (sum, item) =>
            sum + MoneyCents.fromDouble(item.precoUnitario * item.quantidade),
      );

  @override
  double get total => totalCents.toDouble();

  @override
  void clear() {
    _selectedCustomer = null;
    _cart.clear();
    _paymentType = 'a_vista';
    notifyListeners();
  }

  @override
  void setCustomer(ClienteModel customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  @override
  void setPaymentType(String type) {
    _paymentType = type;
    notifyListeners();
  }

  @override
  void addToCart(ProdutoModel product, int quantity) {
    _cart.add(
      ItemVendaModel(
        vendaId: '',
        produtoId: product.localId ?? '',
        produtoNome: product.nome,
        quantidade: quantity,
        precoUnitario: product.valorVenda,
        custoUnitario: product.precoCusto,
      ),
    );
    notifyListeners();
  }

  @override
  void removeFromCart(int index) {
    _cart.removeAt(index);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncGateway implements SyncGateway {
  SyncReport get _report {
    final now = DateTime(2026, 12, 19);
    return SyncReport(
      scope: SyncScope.sales,
      startedAt: now,
      completedAt: now,
      pushed: 0,
      received: 0,
      saved: 0,
      deferred: 0,
      issues: const [],
    );
  }

  @override
  Future<SyncReport> syncAll() async => _report;

  @override
  Future<SyncReport> syncCustomersFromServer() async => _report;

  @override
  Future<SyncReport> syncProductsFromServer() async => _report;

  @override
  Future<SyncReport> syncSalesFromServer() async => _report;
}
