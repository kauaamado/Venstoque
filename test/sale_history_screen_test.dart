import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/providers/sale_provider.dart';
import 'package:venstoque/providers/sync_controller.dart';
import 'package:venstoque/screens/sales/sale_history_screen.dart';
import 'package:venstoque/services/sync_gateway.dart';
import 'package:venstoque/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('exibe total, lucro e valor pendente por mês', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final sales = _FakeSaleProvider();
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(sales.dispose);
    addTearDown(sync.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<SyncController>.value(value: sync),
        ],
        child: const MaterialApp(home: SalesHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Total: ${AppFormatters.formatCurrency(100)}'),
      findsOneWidget,
    );
    expect(
      find.text('Lucro: ${AppFormatters.formatCurrency(50)}'),
      findsOneWidget,
    );
    expect(
      find.text('Pendente: ${AppFormatters.formatCurrency(80)}'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('não calcula lucro de vendas do sistema antigo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final sales = _FakeSaleProvider(
      history: [
        {
          'data_venda': DateTime(2025, 5, 10).toIso8601String(),
          'valor_total': 100.0,
          'tipo_pagamento': 'a_vista',
          'legacy_id': 7,
          'clientes': {'nome': 'Cliente antigo'},
          'itens_venda': [
            {
              'quantidade': 1,
              'custo_unitario': 0.0,
              'produtos': {'nome': 'Produto antigo'},
            },
          ],
          'parcelas': <Map<String, dynamic>>[],
        },
      ],
    );
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(sales.dispose);
    addTearDown(sync.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<SyncController>.value(value: sync),
        ],
        child: const MaterialApp(home: SalesHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Total: ${AppFormatters.formatCurrency(100)}'),
      findsOneWidget,
    );
    expect(
      find.text('Lucro: ${AppFormatters.formatCurrency(0)}'),
      findsOneWidget,
    );
    expect(
      find.text('Lucro não inclui vendas do sistema antigo'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'meses iniciam recolhidos; tocar no nome do mês não abre, apenas a setinha (>= 48dp) expande e recolhe',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final sales = _FakeSaleProvider();
    final sync = SyncController(_FakeSyncGateway());
    addTearDown(sales.dispose);
    addTearDown(sync.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<SyncController>.value(value: sync),
        ],
        child: const MaterialApp(home: SalesHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Inicia recolhido: evento "Cliente" não deve estar visível.
    expect(find.text('SETEMBRO / 2026'), findsOneWidget);
    expect(find.text('Cliente'), findsNothing);

    // Tocar no título do mês NÃO deve expandir.
    await tester.tap(find.text('SETEMBRO / 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Cliente'), findsNothing);

    // O botão da setinha deve ter área clicável >= 48x48dp e abrir o mês.
    final toggleFinder = find.byTooltip('Expandir mês');
    expect(toggleFinder, findsOneWidget);
    final toggleSize = tester.getSize(toggleFinder);
    expect(toggleSize.width, greaterThanOrEqualTo(48));
    expect(toggleSize.height, greaterThanOrEqualTo(48));

    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();
    expect(find.text('Cliente'), findsNWidgets(2));

    // Tocar novamente na setinha recolhe.
    await tester.tap(find.byTooltip('Recolher mês'));
    await tester.pumpAndSettle();
    expect(find.text('Cliente'), findsNothing);
  });
}

class _FakeSaleProvider extends ChangeNotifier implements SaleProvider {
  _FakeSaleProvider({List<Map<String, dynamic>>? history}) : _history = history;

  final List<Map<String, dynamic>>? _history;

  @override
  bool get isLoading => false;

  @override
  List<Map<String, dynamic>> get salesHistory =>
      _history ??
      [
        {
          'data_venda': DateTime(2026, 8, 10).toIso8601String(),
          'valor_total': 100.0,
          'tipo_pagamento': 'parcelado',
          'clientes': {'nome': 'Cliente'},
          'itens_venda': [
            {
              'quantidade': 1,
              'custo_unitario': 50.0,
              'produtos': {'nome': 'Produto'},
            },
          ],
          'parcelas': [
            {
              'numero_parcela': 1,
              'valor': 80.0,
              'data_vencimento': DateTime(2026, 9, 10).toIso8601String(),
              'status': 'pendente',
            },
            {
              'numero_parcela': 2,
              'valor': 20.0,
              'data_vencimento': DateTime(2026, 9, 20).toIso8601String(),
              'status': 'pago',
            },
          ],
        },
      ];

  @override
  Future<void> loadSales() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSyncGateway implements SyncGateway {
  SyncReport get _report {
    final now = DateTime(2026, 8, 6);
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
