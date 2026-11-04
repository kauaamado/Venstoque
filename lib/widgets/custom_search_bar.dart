import 'package:flutter/material.dart';

/// Campo de busca reutilizável.
///
/// Use [onChanged] para filtrar a cada tecla (listas pequenas) ou
/// [onSubmitted] para buscar só quando o usuário confirmar no teclado
/// (listas grandes). Limpar o campo notifica os dois com texto vazio.
class CustomSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const CustomSearchBar({
    super.key,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: widget.onSubmitted != null
          ? TextInputAction.search
          : TextInputAction.done,
      decoration: InputDecoration(
        labelText: widget.hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _hasText
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  setState(() => _hasText = false);
                  widget.onChanged?.call('');
                  widget.onSubmitted?.call('');
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onChanged: (value) {
        setState(() => _hasText = value.isNotEmpty);
        widget.onChanged?.call(value);
      },
      onSubmitted: widget.onSubmitted,
    );
  }
}
