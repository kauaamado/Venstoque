import 'package:flutter_test/flutter_test.dart';
import 'package:venstoque/models/produto_model.dart';
import 'package:venstoque/utils/product_display_formatter.dart';

void main() {
  test('formata Copos e Garrafas sem duplicar palavras entre marca e modelo',
      () {
    const copo = ProdutoModel(
      nome: 'Copo Térmico',
      categoria: 'Copos e Cuias',
      fornecedor: '',
      cor: 'Azul',
      modelo: 'Stanley',
      atributos: {
        'marca': 'Stanley',
        'capacidade': '1.200ml',
        'estampa': 'Stitch',
      },
      precoCusto: 0,
      valorVenda: 75,
      quantidadeEstoque: 0,
    );

    expect(
      ProductDisplayFormatter.format(copo),
      'Copo Térmico Stanley Azul 1.200ml Stitch',
    );
  });

  test('formata Roupas na ordem modelo/tecido, cor, tamanho, gênero e estampa',
      () {
    const roupa = ProdutoModel(
      nome: 'Camisa',
      categoria: 'Roupas',
      fornecedor: '',
      cor: 'Branca',
      atributos: {
        'tamanho': 'G',
        'genero': 'Feminina',
        'estampa': 'Flamengo',
      },
      precoCusto: 0,
      valorVenda: 180,
      quantidadeEstoque: 0,
    );

    expect(
      ProductDisplayFormatter.format(roupa),
      'Camisa Branca G Feminina Flamengo',
    );
  });

  test('formata Eletrônicos com Alpha Gold e potência', () {
    const caixa = ProdutoModel(
      nome: 'Caixa de Som',
      categoria: 'Eletrônicos',
      fornecedor: '',
      modelo: 'Alpha Gold',
      atributos: {
        'marca': 'Alpha Gold',
        'capacidade': '15W',
      },
      precoCusto: 0,
      valorVenda: 100,
      quantidadeEstoque: 0,
    );

    expect(
      ProductDisplayFormatter.format(caixa),
      'Caixa de Som Alpha Gold 15W',
    );
  });

  test('preserva nome natural em Perfumes, Serviços e Celulares', () {
    const perfume = ProdutoModel(
      nome: 'Asad Bourbon',
      categoria: 'Perfumes · Masculino',
      fornecedor: '',
      cor: 'Preto',
      precoCusto: 0,
      valorVenda: 250,
      quantidadeEstoque: 0,
    );
    const servico = ProdutoModel(
      nome: 'Assinatura IPTV',
      categoria: 'Serviços',
      fornecedor: '',
      precoCusto: 15,
      valorVenda: 25,
      quantidadeEstoque: 0,
    );
    const celular = ProdutoModel(
      nome: 'Poco C85',
      categoria: 'Celulares',
      fornecedor: '',
      cor: 'Preto',
      atributos: {'capacidade': '8GB/256GB'},
      precoCusto: 0,
      valorVenda: 1200,
      quantidadeEstoque: 0,
    );

    expect(ProductDisplayFormatter.format(perfume), 'Asad Bourbon');
    expect(ProductDisplayFormatter.format(servico), 'Assinatura IPTV');
    expect(ProductDisplayFormatter.format(celular), 'Poco C85 8GB/256GB Preto');
  });

  test('retorna campos de atributos adaptados por categoria', () {
    final garrafas = ProductDisplayFormatter.attributeFieldsForCategory(
      'Garrafas',
    ).map((f) => f.key).toList();
    final roupas = ProductDisplayFormatter.attributeFieldsForCategory(
      'Roupas',
    ).map((f) => f.key).toList();
    final servicos = ProductDisplayFormatter.attributeFieldsForCategory(
      'Serviços',
    );

    expect(garrafas, ['marca', 'capacidade', 'estampa']);
    expect(roupas, ['tecido', 'tamanho', 'genero', 'estampa']);
    expect(servicos, isEmpty);
  });
}
