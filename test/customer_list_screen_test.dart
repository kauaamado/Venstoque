import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/cliente_model.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/providers/customer_provider.dart';
import 'package:venstoque/providers/sale_provider.dart';
import 'package:venstoque/providers/sync_controller.dart';
import 'package:venstoque/screens/customers/customer_list_screen.dart';
import 'package:venstoque/services/sync_gateway.dart';

void main() {
  Widget buildSubject({
    required _FakeCustomerProvider customers,
    required _FakeSaleProvider sales,
    required SyncController sync,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CustomerProvider>.value(value: customers),
        ChangeNotifierProvider<SaleProvider>.value(value: sales),
        ChangeNotifierProvider<SyncController>.value(value: sync),
      ],
      child: const MaterialApp(home: CustomerListScreen()),
    );
  }

  testWidgets('não lista clientes soltos até pesquisar ou escolher um filtro',
      (tester) async {
    final customers = _FakeCustomerProvider([
      const ClienteModel(
        localId: '1',
        nome: 'Ana Souza',
        celular: '11999990001',
        referencia: '',
        observacoes: '',
      ),
      const ClienteModel(
        localId: '2',
        nome: 'Bruno Lima',
        celular: '11999990002',
        referencia: '',
        observacoes: '',
      ),
    ]);
    final sales = _FakeSaleProvider({
      '1': {'totalPendente': 50.0, 'totalComprado': 200.0},
      '2': {'totalPendente': 400.0, 'totalComprado': 500.0},
    });
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(() {
      customers.dispose();
      sales.dispose();
      sync.dispose();
    });

    await tester.pumpWidget(
      buildSubject(customers: customers, sales: sales, sync: sync),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Pesquise um cliente pelo nome ou escolha um filtro para listar.',
      ),
      findsOneWidget,
    );
    expect(find.text('Ana Souza'), findsNothing);
    expect(find.text('Bruno Lima'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('Bruno Lima'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Inexistente');
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Nenhum cliente encontrado.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(
      find.text(
        'Pesquise um cliente pelo nome ou escolha um filtro para listar.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maiores Devedores').last);
    await tester.pumpAndSettle();

    final brunoY = tester.getTopLeft(find.text('Bruno Lima')).dy;
    final anaY = tester.getTopLeft(find.text('Ana Souza')).dy;
    expect(brunoY, lessThan(anaY));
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

class _FakeSaleProvider extends ChangeNotifier implements SaleProvider {
  _FakeSaleProvider(this._insights);

  final Map<String, Map<String, dynamic>> _insights;

  @override
  Map<String, dynamic>? getCachedInsights(String customerLocalId) =>
      _insights[customerLocalId];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncGateway implements SyncGateway {
  SyncReport get _report {
    final now = DateTime(2026, 12, 19);
    return SyncReport(
      scope: SyncScope.customers,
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
