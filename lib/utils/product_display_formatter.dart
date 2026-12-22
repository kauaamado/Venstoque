import '../models/produto_model.dart';

class CategoryAttributeField {
  const CategoryAttributeField({
    required this.key,
    required this.label,
    required this.hint,
  });

  final String key;
  final String label;
  final String hint;
}

/// Regras de atributos variáveis por categoria e formatação automática do nome
/// exibido do produto (espelha `public.format_product_display_name` no Supabase).
class ProductDisplayFormatter {
  static List<CategoryAttributeField> attributeFieldsForCategory(
    String? category,
  ) {
    final normalized = (category ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    if (normalized.startsWith('perfume') ||
        normalized == 'serviços' ||
        normalized == 'servicos') {
      return const [];
    }
    if (normalized == 'garrafas') {
      return const [
        CategoryAttributeField(
          key: 'marca',
          label: 'Marca',
          hint: 'Ex.: Stanley',
        ),
        CategoryAttributeField(
          key: 'capacidade',
          label: 'Capacidade',
          hint: 'Ex.: 600ml, 800ml, 1.100ml',
        ),
        CategoryAttributeField(
          key: 'estampa',
          label: 'Estampa / Tema (opcional)',
          hint: 'Ex.: Farm, Stitch, Floral, Botafogo',
        ),
      ];
    }
    if (normalized == 'copos e cuias') {
      return const [
        CategoryAttributeField(
          key: 'marca',
          label: 'Marca',
          hint: 'Ex.: Stanley',
        ),
        CategoryAttributeField(
          key: 'capacidade',
          label: 'Capacidade',
          hint: 'Ex.: 200ml, 450ml, 1.200ml',
        ),
        CategoryAttributeField(
          key: 'estampa',
          label: 'Estampa / Time (opcional)',
          hint: 'Ex.: Flamengo, Vasco, Botafogo, Stitch',
        ),
        CategoryAttributeField(
          key: 'material',
          label: 'Material (opcional)',
          hint: 'Ex.: Inox, Madeira, Vidro',
        ),
      ];
    }
    if (normalized == 'relógios' || normalized == 'relogios') {
      return const [
        CategoryAttributeField(
          key: 'marca',
          label: 'Marca',
          hint: 'Ex.: Casio, G-Shock',
        ),
        CategoryAttributeField(
          key: 'tamanho',
          label: 'Tamanho / Caixa (opcional)',
          hint: 'Ex.: 44mm, Mini',
        ),
      ];
    }
    if (normalized == 'roupas') {
      return const [
        CategoryAttributeField(
          key: 'tecido',
          label: 'Tecido',
          hint: 'Ex.: Elastano, Jeans, Dry Fit, Poliéster',
        ),
        CategoryAttributeField(
          key: 'tamanho',
          label: 'Tamanho',
          hint: 'Ex.: P, M, G, GG, 42',
        ),
        CategoryAttributeField(
          key: 'genero',
          label: 'Gênero (opcional)',
          hint: 'Ex.: Masculina, Feminina, Infantil',
        ),
        CategoryAttributeField(
          key: 'estampa',
          label: 'Estampa / Time (opcional)',
          hint: 'Ex.: Brasil, Flamengo, Portugal',
        ),
      ];
    }
    if (normalized == 'eletrônicos' || normalized == 'eletronicos') {
      return const [
        CategoryAttributeField(
          key: 'marca',
          label: 'Marca',
          hint: 'Ex.: Alpha Gold',
        ),
        CategoryAttributeField(
          key: 'capacidade',
          label: 'Potência / Capacidade',
          hint: 'Ex.: 15W, 60W, 10.000mAh, 20.000mAh',
        ),
      ];
    }
    if (normalized == 'celulares') {
      return const [
        CategoryAttributeField(
          key: 'marca',
          label: 'Marca',
          hint: 'Ex.: Apple, Xiaomi, Samsung',
        ),
        CategoryAttributeField(
          key: 'capacidade',
          label: 'Memória / Armazenamento',
          hint: 'Ex.: 128GB, 8GB/256GB',
        ),
      ];
    }
    if (normalized == 'beleza e cosméticos' ||
        normalized == 'beleza e cosmeticos') {
      return const [
        CategoryAttributeField(
          key: 'marca',
          label: 'Marca / Linha',
          hint: 'Ex.: Angel',
        ),
        CategoryAttributeField(
          key: 'fragancia',
          label: 'Fragrância / Tema (opcional)',
          hint: 'Ex.: Vanilla, Frozen',
        ),
      ];
    }
    return const [
      CategoryAttributeField(
        key: 'marca',
        label: 'Marca (opcional)',
        hint: 'Ex.: Nike, Alpha Gold',
      ),
      CategoryAttributeField(
        key: 'tamanho',
        label: 'Tamanho / Capacidade (opcional)',
        hint: 'Ex.: Adulto, Infantil, G',
      ),
      CategoryAttributeField(
        key: 'estampa',
        label: 'Estampa / Tema (opcional)',
        hint: 'Ex.: Vasco, Floral',
      ),
    ];
  }

  static String format(ProdutoModel product) {
    return formatFields(
      nome: product.nome,
      categoria: product.categoria,
      cor: product.cor,
      modelo: product.modelo,
      atributos: product.atributos,
    );
  }

  static String formatFields({
    required String nome,
    String? categoria,
    String? cor,
    String? modelo,
    Map<String, String> atributos = const {},
  }) {
    final base = nome.trim();
    if (base.isEmpty) return '';

    final cat = (categoria ?? '').trim().toLowerCase();
    if (cat.startsWith('perfume') || cat == 'serviços' || cat == 'servicos') {
      return base;
    }

    final List<String?> tokens;
    if (cat == 'celulares') {
      tokens = [
        atributos['capacidade'],
        cor,
      ];
    } else if (cat == 'roupas') {
      tokens = [
        modelo,
        atributos['tecido'],
        cor,
        atributos['tamanho'],
        atributos['genero'],
        atributos['estampa'],
      ];
    } else {
      tokens = [
        atributos['marca'],
        modelo,
        cor,
        atributos['capacidade'],
        atributos['tamanho'],
        atributos['estampa'],
        atributos['fragancia'],
      ];
    }

    var result = base;
    for (final raw in tokens) {
      final clean = (raw ?? '').trim();
      if (clean.isEmpty) continue;
      if (!result.toLowerCase().contains(clean.toLowerCase())) {
        result = '$result $clean';
      }
    }
    return result;
  }
}
