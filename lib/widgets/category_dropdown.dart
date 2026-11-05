import 'package:flutter/material.dart';

import '../providers/category_provider.dart';
import 'catalog_dropdown.dart';

/// Seletor de categoria alimentado pelo catálogo da empresa.
class CategoryDropdown extends StatelessWidget {
  const CategoryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  static const addNewLabel = 'Adicionar nova categoria…';

  @override
  Widget build(BuildContext context) {
    return CatalogDropdown<CategoryProvider>(
      label: 'Categoria',
      addLabel: addNewLabel,
      newTitle: 'Nova categoria',
      value: value,
      onChanged: onChanged,
      validator: validator,
    );
  }
}
