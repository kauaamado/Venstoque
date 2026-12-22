import 'package:flutter_test/flutter_test.dart';

import '../tool/legacy_catalog_2026_core.dart';

void main() {
  final jan2026Millis = DateTime.utc(2026, 2, 10, 12).millisecondsSinceEpoch;
  final dec2025Millis = DateTime.utc(2025, 12, 20, 12).millisecondsSinceEpoch;

  test('ignora vendas anteriores a 2026 e linhas de ruído financeiro', () {
    final sales = [
      {
        'q': 1,
        'z': dec2025Millis,
        'w': 100.0,
        'y': '01 Garrafa Térmica 800ml\nPagamento 10/01/2026',
      },
      {
        'q': 2,
        'z': jan2026Millis,
        'w': 150.0,
        'y':
            '01 Garrafa Térmica 800ml R\$150,00\nEntrada R\$50,00\n2x R\$50,00\nGarantia 3 meses.\nObrigado pela preferência.',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: const {},
    );

    expect(result.length, 1);
    expect(result.first.nome, 'Garrafa Térmica');
    expect(result.first.nomeExibicao, 'Garrafa Térmica 800ml');
    expect(result.first.grupo, CatalogPriorityGroup.garrafas);
    expect(result.first.ocorrencias, 1);
    expect(result.first.valorVendaCentavos, 15000);
  });

  test('consolida erros de digitação e plurais óbvios sem duplicar', () {
    final sales = [
      {
        'q': 10,
        'z': jan2026Millis,
        'w': 250.0,
        'y': '01 relógio smartch watch',
      },
      {
        'q': 11,
        'z': jan2026Millis + 1000,
        'w': 300.0,
        'y': '01 relogio smatch',
      },
      {
        'q': 12,
        'z': jan2026Millis + 2000,
        'w': 200.0,
        'y': '02 smartch watch',
      },
      {
        'q': 13,
        'z': jan2026Millis + 3000,
        'w': 80.0,
        'y': '02 tolhas',
      },
      {
        'q': 14,
        'z': jan2026Millis + 4000,
        'w': 90.0,
        'y': '01 toalha',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: const {},
    );

    final watches =
        result.where((e) => e.grupo == CatalogPriorityGroup.relogios).toList();
    expect(watches.length, 1);
    expect(watches.first.nome, 'Smartwatch');
    expect(watches.first.ocorrencias, 3);

    final towels =
        result.where((e) => e.nome.toLowerCase().contains('toalha')).toList();
    expect(towels.length, 1);
    expect(towels.first.nome, 'Toalha');
    expect(towels.first.ocorrencias, 2);
  });

  test('preserva variações de ml, cor, estampa e time como produtos separados',
      () {
    final sales = [
      {
        'q': 20,
        'z': jan2026Millis,
        'w': 120.0,
        'y': '01 garrafa térmica 800ml\n01 garrafa térmica 800ml rosa',
      },
      {
        'q': 21,
        'z': jan2026Millis,
        'w': 180.0,
        'y': '01 cuia vasco\n01 cuia flamengo',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: const {},
    );

    final names = result.map((e) => e.nomeExibicao).toList();
    expect(
        names,
        containsAll([
          'Garrafa Térmica 800ml',
          'Garrafa Térmica Rosa 800ml',
          'Cuia Vasco',
          'Cuia Flamengo',
        ]));
    expect(result.length, 4);
  });

  test('bloqueia duplicata contra produtos ativos já existentes no banco', () {
    final sales = [
      {
        'q': 30,
        'z': jan2026Millis,
        'w': 650.0,
        'y':
            '01 perfume club de nuit R\$350,00\n01 asad black R\$300,00\n01 garrafa térmica 600ml R\$100,00',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: {
        normalizeProductKey('Club de Nuit'),
        normalizeProductKey('Asad Black'),
      },
    );

    expect(result.length, 1);
    expect(result.first.nome, 'Garrafa Térmica');
    expect(result.first.nomeExibicao, 'Garrafa Térmica 600ml');
  });

  test('ordena por prioridade Garrafas -> Copos -> Relógios -> Outros', () {
    final sales = [
      {
        'q': 40,
        'z': jan2026Millis,
        'w': 500.0,
        'y':
            '01 ventilador\n01 relógio casio\n01 cuia botafogo\n01 garrafa infantil',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: const {},
    );

    expect(
      result.map((e) => e.grupo).toList(),
      [
        CatalogPriorityGroup.garrafas,
        CatalogPriorityGroup.copos,
        CatalogPriorityGroup.relogios,
        CatalogPriorityGroup.outros,
      ],
    );
  });

  test(
      'remove preços com ponto final, prefixo 01 colado, usa categoria Roupas e preserva 1.100ml / 10.000 / s11',
      () {
    final sales = [
      {
        'q': 50,
        'z': jan2026Millis,
        'w': 400.0,
        'y':
            '01 garrafa infantil R\$45,00.\n01 garrafa térmica 1.100\n01 smartch watch s11\n01camisa Portugal R\$80,00\n01 carregador portátil 10.000\n\$100 - 15/12 pago\nR\$200 = R\$250',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: const {},
    );

    final names = result.map((e) => e.nomeExibicao).toList();
    expect(names, contains('Garrafa Infantil'));
    expect(names, contains('Garrafa Térmica 1.100ml'));
    expect(names, contains('Smartwatch S11'));
    expect(names, contains('Camisa Portugal'));
    expect(names, contains('Carregador Portátil 10.000'));
    expect(names.any((n) => n.contains('R\$') || n.contains('\$')), isFalse);

    final shirt = result.firstWhere((e) => e.nome.contains('Camisa'));
    expect(shirt.categoria, 'Roupas');
    expect(shirt.atributos['estampa'], 'Portugal');
    expect(shirt.valorVendaCentavos, 8000);
  });

  test('separa nome base limpo e atributos e gera nomeExibicao padrão', () {
    final sales = [
      {
        'q': 60,
        'z': jan2026Millis,
        'w': 75.0,
        'y': '01 copo térmico stanley azul 1.200ml stitch R\$75,00',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: const {},
    );

    expect(result.length, 1);
    final item = result.first;
    expect(item.nome, 'Copo Térmico');
    expect(item.cor, 'Azul');
    expect(item.modelo, 'Stanley');
    expect(item.atributos['marca'], 'Stanley');
    expect(item.atributos['capacidade'], '1.200ml');
    expect(item.atributos['estampa'], 'Stitch');
    expect(item.nomeExibicao, 'Copo Térmico Stanley Azul 1.200ml Stitch');
  });

  test(
      'cruza perfumes por apelido/subcadeia contra os 487 ativos sem duplicar e classifica Casa/Barbearia',
      () {
    final sales = [
      {
        'q': 70,
        'z': jan2026Millis,
        'w': 500.0,
        'y':
            '01 club de nuit\n01 perfume asad black\n01 yara rosa\n02 toalhas\n01 maquina barbear\n01 cabo tipo c\n01 bone\nData\nTodo dia\nNa',
      },
    ];

    final result = extractCuratedCatalog2026(
      sales: sales,
      existingActiveProductNamesNormalized: {
        'club de nuit intense man',
        'asad',
        'yara',
      },
    );

    final names = result.map((e) => e.nome).toList();
    expect(names, isNot(contains('Club de Nuit')));
    expect(names, isNot(contains('Asad Black')));
    expect(names, isNot(contains('Yara Rosa')));
    expect(names, isNot(contains('Data')));
    expect(names, isNot(contains('Na')));

    expect(
      result.firstWhere((e) => e.nome == 'Toalha').categoria,
      'Casa e Banho',
    );
    expect(
      result.firstWhere((e) => e.nome == 'Máquina Barbear').categoria,
      'Barbearia e Higiene',
    );
    expect(
      result.firstWhere((e) => e.nome == 'Cabo Tipo C').categoria,
      'Eletrônicos',
    );
    expect(
      result.firstWhere((e) => e.nome == 'Boné').categoria,
      'Roupas',
    );
  });
}
