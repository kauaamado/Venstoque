import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/produto_model.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/models/venda_model.dart';
import 'package:venstoque/providers/sale_provider.dart';
import 'package:venstoque/providers/stock_provider.dart';
import 'package:venstoque/providers/sync_controller.dart';
import 'package:venstoque/screens/dashboard/dashboard_screen.dart';
import 'package:venstoque/services/sync_gateway.dart';
import 'package:venstoque/utils/formatters.dart';

void main() {
  testWidgets(
      'exibe "Total vendido (últimos 12 meses)" no lugar de "Total comprado"',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final sales = _FakeSaleProvider(
      sales: [
        VendaModel(
          localId: 'v-1',
          clienteId: 'c-1',
          dataVenda: DateTime.now().subtract(const Duration(days: 5)),
          valorTotal: 500.0,
          valorEntrada: 0,
          desconto: 0,
          tipoPagamento: 'a_vista',
          observacoes: '',
        ),
      ],
      receivables: [
        {'valor': 250.0},
      ],
    );
    final stock = _FakeStockProvider([
      const ProdutoModel(
        localId: 'p-1',
        nome: 'Perfume A',
        categoria: 'Perfumes',
        fornecedor: 'F1',
        precoCusto: 50,
        valorVenda: 100,
        quantidadeEstoque: 10,
      ),
    ]);
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(() {
      sales.dispose();
      stock.dispose();
      sync.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<StockProvider>.value(value: stock),
          ChangeNotifierProvider<SyncController>.value(value: sync),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total vendido (últimos 12 meses)'), findsOneWidget);
    expect(find.text('Total comprado (últimos 12 meses)'), findsNothing);
    expect(find.text('Total a receber'), findsOneWidget);
    expect(find.text(AppFormatters.formatCurrency(500.0)), findsOneWidget);
    expect(find.text(AppFormatters.formatCurrency(250.0)), findsOneWidget);
  });
}

class _FakeSaleProvider extends ChangeNotifier implements SaleProvider {
  _FakeSaleProvider({
    required List<VendaModel> sales,
    required List<Map<String, dynamic>> receivables,
  })  : _sales = sales,
        _receivables = receivables;

  final List<VendaModel> _sales;
  final List<Map<String, dynamic>> _receivables;

  @override
  List<VendaModel> get sales => _sales;

  @override
  List<Map<String, dynamic>> get receivables => _receivables;

  @override
  Future<void> loadSales() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStockProvider extends ChangeNotifier implements StockProvider {
  _FakeStockProvider(this._products);

  final List<ProdutoModel> _products;

  @override
  List<ProdutoModel> get products => _products;

  @override
  Future<void> loadProducts() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncGateway implements SyncGateway {
  SyncReport get _report {
    final now = DateTime(2026, 12, 19);
    return SyncReport(
      scope: SyncScope.all,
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
