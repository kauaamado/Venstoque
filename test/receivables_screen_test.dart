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
}

class _FakeSaleProvider extends ChangeNotifier implements SaleProvider {
  _FakeSaleProvider(this._receivables);

  final List<Map<String, dynamic>> _receivables;

  @override
  bool get isLoading => false;

  @override
  List<Map<String, dynamic>> get receivables => _receivables;

  @override
  Future<void> loadSales() async {}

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
