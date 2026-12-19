import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:venstoque/utils/formatters.dart';
import 'package:venstoque/widgets/custom_search_bar.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  test('AppFormatters formata moeda, data e mês/ano consistentemente', () {
    expect(AppFormatters.formatCurrency(1234.5), contains('1.234,50'));
    expect(AppFormatters.formatDate(DateTime(2026, 12, 19)), '19/12/2026');
    expect(
      AppFormatters.formatMonthYear(DateTime(2026, 12, 1)).toLowerCase(),
      'dezembro / 2026',
    );
  });

  testWidgets(
      'CustomSearchBar aplica debounce em onChanged e limpa imediatamente no X',
      (tester) async {
    final values = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomSearchBar(
            hintText: 'Buscar...',
            debounceDuration: const Duration(milliseconds: 200),
            onChanged: values.add,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'mar');
    await tester.pump(const Duration(milliseconds: 100));
    expect(values, isEmpty);

    await tester.enterText(find.byType(TextField), 'maria');
    await tester.pump(const Duration(milliseconds: 220));
    expect(values, ['maria']);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(values, ['maria', '']);
  });

  testWidgets('CustomSearchBar cancela timer no dispose sem erro',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomSearchBar(
            hintText: 'Buscar...',
            debounceDuration: const Duration(milliseconds: 300),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 350));
  });
}
