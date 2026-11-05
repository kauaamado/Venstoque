import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/produto_model.dart';
import 'package:venstoque/providers/stock_provider.dart';
import 'package:venstoque/providers/supplier_provider.dart';
import 'package:venstoque/screens/stock/register_entry_screen.dart';

void main() {
  testWidgets('abre o formulário sem chaves duplicadas', (tester) async {
    final provider = _FakeStockProvider();
    final suppliers = _FakeSupplierProvider();
    addTearDown(provider.dispose);
    addTearDown(suppliers.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<StockProvider>.value(value: provider),
          ChangeNotifierProvider<SupplierProvider>.value(value: suppliers),
        ],
        child: const MaterialApp(home: RegisterEntryScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Registrar Entrada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeStockProvider extends ChangeNotifier implements StockProvider {
  @override
  List<ProdutoModel> get products => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSupplierProvider extends ChangeNotifier implements SupplierProvider {
  @override
  List<String> get names => const ['Alfa'];

  @override
  String? get errorMessage => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
