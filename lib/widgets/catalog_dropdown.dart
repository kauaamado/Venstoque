import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalog_provider.dart';
import '../utils/constants.dart';

/// Seletor alimentado por um catálogo da empresa, com a opção de cadastrar
/// um novo item sem sair do formulário.
class CatalogDropdown<T extends CatalogProvider> extends StatefulWidget {
  const CatalogDropdown({
    super.key,
    required this.label,
    required this.addLabel,
    required this.newTitle,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final String addLabel;
  final String newTitle;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  @override
  State<CatalogDropdown<T>> createState() => _CatalogDropdownState<T>();
}

class _CatalogDropdownState<T extends CatalogProvider>
    extends State<CatalogDropdown<T>> {
  static const _addNewValue = '\u0000adicionar-item';

  final _fieldKey = GlobalKey<FormFieldState<String>>();

  String? get _current {
    final trimmed = widget.value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  void didUpdateWidget(CatalogDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      // `didChange` notifica o Form (setState de um ancestral), o que não pode
      // ocorrer durante o build: adia para depois do frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fieldKey.currentState?.didChange(_current);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<T>();
    final names = provider.names;
    final current = _current;
    final options = [
      if (current != null && !names.contains(current)) current,
      ...names,
    ];

    return DropdownButtonFormField<String>(
      key: _fieldKey,
      initialValue: current,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: provider.errorMessage,
        helperStyle: const TextStyle(color: AppColors.error),
      ),
      items: [
        for (final name in options)
          DropdownMenuItem(value: name, child: Text(name)),
        DropdownMenuItem(
          value: _addNewValue,
          child: Text(widget.addLabel),
        ),
      ],
      onChanged: (selected) async {
        if (selected != _addNewValue) {
          widget.onChanged(selected);
          return;
        }
        final created = await _askNewSupplier(context);
        if (!mounted) return;
        // O valor interno da opção "adicionar" não pode ficar no campo.
        _fieldKey.currentState?.didChange(created ?? _current);
        if (created != null) widget.onChanged(created);
      },
      validator: (value) =>
          widget.validator?.call(value == _addNewValue ? null : value),
    );
  }

  Future<String?> _askNewSupplier(BuildContext context) async {
    final provider = context.read<T>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NewItemDialog(title: widget.newTitle),
    );
    if (name == null || !context.mounted) return null;

    try {
      return await provider.add(name);
    } on ArgumentError {
      if (context.mounted) _showError(context, 'Informe o nome.');
    } catch (_) {
      if (context.mounted) {
        _showError(context, 'Não foi possível cadastrar o item.');
      }
    }
    return null;
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }
}

class _NewItemDialog extends StatefulWidget {
  const _NewItemDialog({required this.title});

  final String title;

  @override
  State<_NewItemDialog> createState() => _NewItemDialogState();
}

class _NewItemDialogState extends State<_NewItemDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nome'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
