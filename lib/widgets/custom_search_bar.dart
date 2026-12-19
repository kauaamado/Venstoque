import 'dart:async';

import 'package:flutter/material.dart';

/// Campo de busca reutilizável.
///
/// Use [onChanged] para filtrar a cada tecla (opcionalmente com
/// [debounceDuration] para evitar retrabalho em listas grandes) ou
/// [onSubmitted] para buscar só quando o usuário confirmar no teclado.
/// Limpar o campo notifica os dois imediatamente com texto vazio.
class CustomSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Duration? debounceDuration;

  const CustomSearchBar({
    super.key,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.debounceDuration,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _hasText = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _emitChanged(String value) {
    _debounce?.cancel();
    final duration = widget.debounceDuration;
    if (duration == null || value.isEmpty) {
      widget.onChanged?.call(value);
      return;
    }
    _debounce = Timer(duration, () {
      if (!mounted) return;
      widget.onChanged?.call(value);
    });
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
                tooltip: 'Limpar busca',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _debounce?.cancel();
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
        if (_hasText != value.isNotEmpty) {
          setState(() => _hasText = value.isNotEmpty);
        }
        _emitChanged(value);
      },
      onSubmitted: (value) {
        _debounce?.cancel();
        widget.onSubmitted?.call(value);
      },
    );
  }
}
