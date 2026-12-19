import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/produto_model.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/providers/stock_provider.dart';
import 'package:venstoque/providers/sync_controller.dart';
import 'package:venstoque/screens/stock/stock_management_screen.dart';
import 'package:venstoque/services/sync_gateway.dart';

void main() {
  testWidgets(
      'não despeja produtos na abertura; exibe card compacto após filtro por categoria ou busca',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final stock = _FakeStockProvider([
      const ProdutoModel(
        localId: 'p-1',
        nome: 'Perfume Khamrah',
        categoria: 'Perfumes',
        fornecedor: 'Importadora Sul',
        precoCusto: 120.0,
        valorVenda: 250.0,
        quantidadeEstoque: 8,
      ),
      const ProdutoModel(
        localId: 'p-2',
        nome: 'Relógio G-Shock',
        categoria: 'Relógios',
        fornecedor: 'Distribuidora SP',
        precoCusto: 90.0,
        valorVenda: 200.0,
        quantidadeEstoque: 2,
      ),
    ]);
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(() {
      stock.dispose();
      sync.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<StockProvider>.value(value: stock),
          ChangeNotifierProvider<SyncController>.value(value: sync),
        ],
        child: const MaterialApp(home: StockManagementScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Estado inicial sob demanda: não lista produtos soltos.
    expect(
      find.text('Pesquise um produto ou selecione uma categoria para listar.'),
      findsOneWidget,
    );
    expect(find.text('Perfume Khamrah'), findsNothing);
    expect(find.text('Relógio G-Shock'), findsNothing);

    // Filtra por categoria "Perfumes".
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfumes').last);
    await tester.pumpAndSettle();

    expect(find.text('Perfume Khamrah'), findsOneWidget);
    expect(find.text('Relógio G-Shock'), findsNothing);
    expect(find.textContaining('Importadora Sul'), findsOneWidget);
    expect(find.textContaining('120,00'), findsOneWidget);
    expect(find.text('Qtd: 8'), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
  });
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

class _FakeSyncGateway implements SyncGateway {
  SyncReport get _report {
    final now = DateTime(2026, 12, 19);
    return SyncReport(
      scope: SyncScope.products,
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
