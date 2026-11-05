import 'package:flutter/material.dart';

import '../providers/supplier_provider.dart';
import 'catalog_dropdown.dart';

/// Seletor de fornecedor alimentado pelo catálogo da empresa.
class SupplierDropdown extends StatelessWidget {
  const SupplierDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  static const addNewLabel = 'Adicionar novo fornecedor…';

  @override
  Widget build(BuildContext context) {
    return CatalogDropdown<SupplierProvider>(
      label: 'Fornecedor',
      addLabel: addNewLabel,
      newTitle: 'Novo fornecedor',
      value: value,
      onChanged: onChanged,
      validator: validator,
    );
  }
}
