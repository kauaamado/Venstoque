import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venstoque/widgets/custom_search_bar.dart';

void main() {
  Future<void> pumpBar(
    WidgetTester tester, {
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomSearchBar(
            hintText: 'Buscar cliente pelo nome...',
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
        ),
      ),
    );
  }

  testWidgets('só busca ao confirmar com Enter', (tester) async {
    final submitted = <String>[];
    await pumpBar(tester, onSubmitted: submitted.add);

    await tester.enterText(find.byType(TextField), 'maria');
    await tester.pump();
    expect(submitted, isEmpty);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(submitted, ['maria']);
  });

  testWidgets('limpar a busca avisa a confirmação com texto vazio',
      (tester) async {
    final submitted = <String>[];
    await pumpBar(tester, onSubmitted: submitted.add);

    await tester.enterText(find.byType(TextField), 'maria');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();

    expect(submitted, ['']);
  });

  testWidgets('continua avisando cada alteração quando usa onChanged',
      (tester) async {
    final changed = <String>[];
    await pumpBar(tester, onChanged: changed.add);

    await tester.enterText(find.byType(TextField), 'ar');
    await tester.pump();

    expect(changed, ['ar']);
  });
}
