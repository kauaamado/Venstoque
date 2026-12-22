import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/providers/sale_provider.dart';
import 'package:venstoque/providers/store_name_provider.dart';
import 'package:venstoque/providers/sync_controller.dart';
import 'package:venstoque/screens/sales/receivable_detail_screen.dart';
import 'package:venstoque/screens/sales/receivables_screen.dart';
import 'package:venstoque/services/sync_gateway.dart';

void main() {
  testWidgets(
      'card exibe apenas nome, descrição e vencimento; cobrar e quitar aparecem na tela de detalhe',
      (tester) async {
    final sales = _FakeSaleProvider([
      {
        'local_id': 'p-1',
        'venda_id': 'v-1',
        'numero_parcela': 2,
        'valor': 150.0,
        'data_vencimento': '2025-01-10',
        'vendas': {
          'clientes': {'nome': 'Carla Dias', 'celular': '11999998888'},
          'itens_venda': [
            {
              'produtos': {'nome': 'Perfume Asad'},
            },
          ],
        },
      },
    ]);
    final sync = SyncController(_FakeSyncGateway());
    final storeName = StoreNameProvider(() async => 'Loja Teste');
    addTearDown(() {
      sales.dispose();
      sync.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<SyncController>.value(value: sync),
          Provider<StoreNameProvider>.value(value: storeName),
        ],
        child: const MaterialApp(home: ReceivablesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Carla Dias'), findsOneWidget);
    expect(find.text('Perfume Asad'), findsOneWidget);
    expect(find.text('Vence em: 10/01/2025'), findsOneWidget);
    expect(find.text('COBRAR'), findsNothing);
    expect(find.text('QUITAR'), findsNothing);

    await tester.tap(find.text('Carla Dias'));
    await tester.pumpAndSettle();

    expect(find.byType(ReceivableDetailScreen), findsOneWidget);
    expect(find.text('Cobrar no WhatsApp'), findsOneWidget);
    expect(find.text('Quitar'), findsOneWidget);
    expect(find.textContaining('Multa máx. CDC (2%)'), findsOneWidget);

    final chargeSize = tester.getSize(
      find.ancestor(
        of: find.text('Cobrar no WhatsApp'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    final settleSize = tester.getSize(
      find.ancestor(
        of: find.text('Quitar'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(chargeSize.height, greaterThanOrEqualTo(48));
    expect(settleSize.height, greaterThanOrEqualTo(48));
  });

  testWidgets(
      'no diálogo de quitação, Quitar parcela é o botão principal e Quitar compra toda exige confirmação explícita',
      (tester) async {
    final sales = _FakeSaleProvider([
      {
        'local_id': 'p-1',
        'venda_id': 'v-1',
        'numero_parcela': 1,
        'valor': 100.0,
        'data_vencimento': '2026-12-20',
        'vendas': {
          'clientes': {'nome': 'Jeferson Teste', 'celular': '11999998888'},
          'itens_venda': [
            {
              'produtos': {'nome': 'Relógio'},
            },
          ],
        },
      },
      {
        'local_id': 'p-2',
        'venda_id': 'v-1',
        'numero_parcela': 2,
        'valor': 100.0,
        'data_vencimento': '2027-01-20',
        'vendas': {
          'clientes': {'nome': 'Jeferson Teste', 'celular': '11999998888'},
          'itens_venda': [
            {
              'produtos': {'nome': 'Relógio'},
            },
          ],
        },
      },
    ]);
    final sync = SyncController(_FakeSyncGateway());
    final storeName = StoreNameProvider(() async => 'Loja Teste');
    addTearDown(() {
      sales.dispose();
      sync.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SaleProvider>.value(value: sales),
          ChangeNotifierProvider<SyncController>.value(value: sync),
          Provider<StoreNameProvider>.value(value: storeName),
        ],
        child: MaterialApp(
          home: ReceivableDetailScreen(installment: sales.receivables.first),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Abre o diálogo de pagamento.
    await tester.tap(find.text('Quitar'));
    await tester.pumpAndSettle();

    // "Quitar parcela" deve ser o FilledButton (botão principal preenchido).
    expect(
      find.widgetWithText(FilledButton, 'Quitar parcela'),
      findsOneWidget,
    );
    expect(find.text('Pagamento parcial'), findsOneWidget);

    // "Quitar compra toda" NÃO pode ser o FilledButton principal.
    expect(find.widgetWithText(FilledButton, 'Quitar compra'), findsNothing);
    final settleAllFinder = find.text('Quitar compra toda');
    expect(settleAllFinder, findsOneWidget);

    // Tocar em "Quitar compra toda" deve abrir confirmação explícita sem quitar ainda.
    await tester.tap(settleAllFinder);
    await tester.pumpAndSettle();

    expect(sales.markedAllSaleIds, isEmpty);
    expect(find.text('Confirmar quitação total'), findsOneWidget);

    // Confirmar explicitamente executa a quitação da compra.
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar'));
    await tester.pumpAndSettle();

    expect(sales.markedAllSaleIds, ['v-1']);
  });
}

class _FakeSaleProvider extends ChangeNotifier implements SaleProvider {
  _FakeSaleProvider(this._receivables);

  final List<Map<String, dynamic>> _receivables;
  final List<String> markedAllSaleIds = [];

  @override
  bool get isLoading => false;

  @override
  List<Map<String, dynamic>> get receivables => _receivables;

  @override
  Future<void> loadSales() async {}

  @override
  Future<void> markAllParcelsAsPaid(String saleId) async {
    markedAllSaleIds.add(saleId);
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
