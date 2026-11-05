import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/providers/category_provider.dart';
import 'package:venstoque/widgets/category_dropdown.dart';

class _FakeCategoryProvider extends ChangeNotifier implements CategoryProvider {
  @override
  List<String> get names => const ['Copos', 'Canecas'];

  @override
  String? get errorMessage => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('lista as categorias do catálogo e a opção de adicionar',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<CategoryProvider>.value(
        value: _FakeCategoryProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: CategoryDropdown(value: 'Legada', onChanged: (_) {}),
          ),
        ),
      ),
    );

    expect(find.text('Categoria'), findsOneWidget);
    expect(find.text('Legada'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('Copos'), findsOneWidget);
    expect(find.text('Canecas'), findsOneWidget);
    expect(find.text('Adicionar nova categoria…'), findsOneWidget);
  });
}
