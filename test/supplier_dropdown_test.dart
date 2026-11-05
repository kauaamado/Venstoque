import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:venstoque/providers/supplier_provider.dart';
import 'package:venstoque/widgets/supplier_dropdown.dart';

class _FakeSupplierProvider extends ChangeNotifier implements SupplierProvider {
  _FakeSupplierProvider(this._names);

  final List<String> _names;
  final added = <String>[];

  @override
  List<String> get names => List.unmodifiable(_names);

  @override
  String? get errorMessage => null;

  @override
  Future<String> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('vazio');
    for (final existing in _names) {
      if (existing.toLowerCase() == trimmed.toLowerCase()) return existing;
    }
    added.add(trimmed);
    _names.add(trimmed);
    notifyListeners();
    return trimmed;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester,
  _FakeSupplierProvider provider, {
  String? value,
  ValueChanged<String?>? onChanged,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<SupplierProvider>.value(
      value: provider,
      child: MaterialApp(
        home: Scaffold(
          body: SupplierDropdown(
            value: value,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('lista o catálogo e a opção de adicionar', (tester) async {
    await _pump(tester, _FakeSupplierProvider(['Alfa', 'Beta']));

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('Alfa'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Adicionar novo fornecedor…'), findsOneWidget);
  });

  testWidgets('catálogo vazio mostra só a opção de adicionar', (tester) async {
    await _pump(tester, _FakeSupplierProvider([]));

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('Adicionar novo fornecedor…'), findsOneWidget);
  });

  testWidgets('mantém selecionado um valor legado fora do catálogo',
      (tester) async {
    await _pump(tester, _FakeSupplierProvider(['Alfa']), value: 'Legado');

    expect(find.text('Legado'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();

    expect(find.text('Legado'), findsWidgets);
    expect(find.text('Alfa'), findsOneWidget);
  });

  testWidgets('adicionar novo fornecedor cadastra e seleciona', (tester) async {
    final provider = _FakeSupplierProvider(['Alfa']);
    String? selected;
    await _pump(tester, provider, onChanged: (value) => selected = value);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar novo fornecedor…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Gama');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(provider.added, ['Gama']);
    expect(selected, 'Gama');
  });

  Future<void> pumpForm(
    WidgetTester tester,
    _FakeSupplierProvider provider,
    GlobalKey<FormState> formKey, {
    String? initial,
  }) async {
    String? current = initial;
    await tester.pumpWidget(
      ChangeNotifierProvider<SupplierProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Form(
                key: formKey,
                child: SupplierDropdown(
                  value: current,
                  onChanged: (value) => setState(() => current = value),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Obrigatório'
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openAddDialog(WidgetTester tester) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar novo fornecedor…'));
    await tester.pumpAndSettle();
  }

  testWidgets('cancelar o diálogo não satisfaz o campo obrigatório',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpForm(tester, _FakeSupplierProvider(['Alfa']), formKey);

    await openAddDialog(tester);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(formKey.currentState!.validate(), isFalse);
    expect(find.text('Adicionar novo fornecedor…'), findsNothing);
  });

  testWidgets('cancelar o diálogo restaura o valor anterior', (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpForm(tester, _FakeSupplierProvider(['Alfa']), formKey,
        initial: 'Alfa');

    await openAddDialog(tester);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Alfa'), findsOneWidget);
    expect(find.text('Adicionar novo fornecedor…'), findsNothing);
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('nome vazio no diálogo restaura o valor anterior',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpForm(tester, _FakeSupplierProvider(['Alfa']), formKey,
        initial: 'Alfa');

    await openAddDialog(tester);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Alfa'), findsOneWidget);
    expect(find.text('Adicionar novo fornecedor…'), findsNothing);
  });

  testWidgets('adicionar nome equivalente ao atual não trava a exibição',
      (tester) async {
    final provider = _FakeSupplierProvider(['Alfa']);
    final formKey = GlobalKey<FormState>();
    await pumpForm(tester, provider, formKey, initial: 'Alfa');

    await openAddDialog(tester);
    await tester.enterText(find.byType(TextField), 'Alfa');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Alfa'), findsOneWidget);
    expect(find.text('Adicionar novo fornecedor…'), findsNothing);
  });

  testWidgets('trocar o valor pelo pai dentro de um Form não gera exceção',
      (tester) async {
    final provider = _FakeSupplierProvider(['Alfa', 'Beta']);
    String? current = 'Alfa';
    await tester.pumpWidget(
      ChangeNotifierProvider<SupplierProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Form(
                child: Column(
                  children: [
                    SupplierDropdown(value: current, onChanged: (_) {}),
                    TextButton(
                      onPressed: () => setState(() => current = 'Beta'),
                      child: const Text('trocar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trocar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alfa'), findsNothing);
  });
}
