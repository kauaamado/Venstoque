import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/providers/supplier_provider.dart';
import 'package:venstoque/screens/catalog/catalog_management_screen.dart';

class _FakeSupplierProvider extends ChangeNotifier implements SupplierProvider {
  _FakeSupplierProvider(this._names, [this._usage = const {}]);

  final List<String> _names;
  final Map<String, int> _usage;
  final calls = <String>[];
  Object? addError;

  @override
  List<String> get names => List.unmodifiable(_names);

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<Map<String, int>> usageCounts() async => {
        for (final name in _names) name: _usage[name] ?? 0,
      };

  @override
  Future<int> usageCount(String name) async => _usage[name] ?? 0;

  @override
  Future<String> add(String name) async {
    calls.add('add:$name');
    final error = addError;
    if (error != null) throw error;
    _names.add(name);
    notifyListeners();
    return name;
  }

  @override
  Future<void> rename(String oldName, String newName) async {
    calls.add('rename:$oldName>$newName');
    _names[_names.indexOf(oldName)] = newName;
    notifyListeners();
  }

  @override
  Future<void> remove(String name) async {
    calls.add('remove:$name');
    _names.remove(name);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester tester, _FakeSupplierProvider provider) {
  return tester.pumpWidget(
    ChangeNotifierProvider<SupplierProvider>.value(
      value: provider,
      child: MaterialApp(
        home: CatalogManagementScreen<SupplierProvider>(
          labels: CatalogLabels.fornecedores,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('lista os itens com a quantidade de produtos', (tester) async {
    await _pump(
      tester,
      _FakeSupplierProvider(['Alfa', 'Beta'], {'Alfa': 2, 'Beta': 1}),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alfa'), findsOneWidget);
    expect(find.text('2 produtos'), findsOneWidget);
    expect(find.text('1 produto'), findsOneWidget);
  });

  testWidgets('catálogo vazio mostra a mensagem', (tester) async {
    await _pump(tester, _FakeSupplierProvider([]));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum fornecedor cadastrado.'), findsOneWidget);
  });

  testWidgets('renomear envia o novo nome ao provider', (tester) async {
    final provider = _FakeSupplierProvider(['Alfa']);
    await _pump(tester, provider);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Renomear'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Alfa Ltda');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(provider.calls, ['rename:Alfa>Alfa Ltda']);
    expect(find.text('Alfa Ltda'), findsOneWidget);
  });

  testWidgets('excluir pede confirmação e informa o uso', (tester) async {
    final provider = _FakeSupplierProvider(['Alfa'], {'Alfa': 3});
    await _pump(tester, provider);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    expect(
        find.textContaining('3 produtos usam este fornecedor'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(provider.calls, isEmpty);

    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(provider.calls, ['remove:Alfa']);
    expect(find.text('Nenhum fornecedor cadastrado.'), findsOneWidget);
  });

  testWidgets('erro de validação aparece em uma mensagem', (tester) async {
    final provider = _FakeSupplierProvider([])
      ..addError = ArgumentError.value('  ', 'name', 'Informe o nome.');
    await _pump(tester, provider);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Informe o nome.'), findsOneWidget);
  });
}
