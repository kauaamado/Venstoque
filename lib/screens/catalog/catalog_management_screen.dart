import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/catalog_provider.dart';
import '../../utils/constants.dart';

/// Textos da tela de gestão de um catálogo.
class CatalogLabels {
  const CatalogLabels({
    required this.title,
    required this.addTitle,
    required this.renameTitle,
    required this.emptyMessage,
    required this.deleteMessage,
  });

  final String title;
  final String addTitle;
  final String renameTitle;
  final String emptyMessage;

  /// Texto da confirmação de exclusão, dado o nome e quantos produtos o usam.
  final String Function(String name, int usage) deleteMessage;

  static CatalogLabels get fornecedores => CatalogLabels(
        title: 'Fornecedores',
        addTitle: 'Novo fornecedor',
        renameTitle: 'Renomear fornecedor',
        emptyMessage: 'Nenhum fornecedor cadastrado.',
        deleteMessage: (name, usage) => usage == 0
            ? 'Excluir "$name"?'
            : 'Excluir "$name"? $usage ${usage == 1 ? 'produto usa' : 'produtos usam'} '
                'este fornecedor e continuará com o nome atual.',
      );

  static CatalogLabels get categorias => CatalogLabels(
        title: 'Categorias',
        addTitle: 'Nova categoria',
        renameTitle: 'Renomear categoria',
        emptyMessage: 'Nenhuma categoria cadastrada.',
        deleteMessage: (name, usage) => usage == 0
            ? 'Excluir "$name"?'
            : 'Excluir "$name"? $usage ${usage == 1 ? 'produto usa' : 'produtos usam'} '
                'esta categoria e continuará com o nome atual.',
      );
}

/// Lista, cadastra, renomeia e exclui itens de um catálogo da empresa.
///
/// Renomear propaga o novo nome aos produtos que usam o item; excluir não
/// altera os produtos.
class CatalogManagementScreen<T extends CatalogProvider>
    extends StatefulWidget {
  const CatalogManagementScreen({super.key, required this.labels});

  final CatalogLabels labels;

  @override
  State<CatalogManagementScreen<T>> createState() =>
      _CatalogManagementScreenState<T>();
}

class _CatalogManagementScreenState<T extends CatalogProvider>
    extends State<CatalogManagementScreen<T>> {
  Future<Map<String, int>>? _usage;
  int _usageSignature = -1;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<T>();
    final names = provider.names;

    final signature = Object.hashAll(names);
    if (signature != _usageSignature) {
      _usageSignature = signature;
      _usage = provider.usageCounts();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.labels.title),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: widget.labels.addTitle,
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: names.isEmpty
          ? Center(
              child: Text(
                provider.isLoading
                    ? 'Carregando...'
                    : widget.labels.emptyMessage,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            )
          : FutureBuilder<Map<String, int>>(
              future: _usage,
              builder: (context, snapshot) {
                final usage = snapshot.data ?? const <String, int>{};
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: names.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final name = names[index];
                    final count = usage[name];
                    return ListTile(
                      title: Text(name),
                      subtitle: count == null
                          ? null
                          : Text(
                              count == 1 ? '1 produto' : '$count produtos',
                            ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Renomear',
                            icon: const Icon(Icons.edit),
                            onPressed: () => _rename(name),
                          ),
                          IconButton(
                            tooltip: 'Excluir',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _remove(name),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Future<void> _add() async {
    final name = await _askName(widget.labels.addTitle);
    if (name == null || !mounted) return;
    await _run(() => context.read<T>().add(name));
  }

  Future<void> _rename(String current) async {
    final name = await _askName(widget.labels.renameTitle, initial: current);
    if (name == null || !mounted || name.trim() == current) return;
    await _run(() => context.read<T>().rename(current, name));
  }

  Future<void> _remove(String name) async {
    final usage = await context.read<T>().usageCount(name);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text(widget.labels.deleteMessage(name, usage)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() => context.read<T>().remove(name));
  }

  Future<String?> _askName(String title, {String? initial}) {
    return showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(title: title, initial: initial),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on ArgumentError catch (error) {
      _showError(error.message?.toString() ?? 'Dados inválidos.');
    } catch (error) {
      debugPrint('Erro ao atualizar o catálogo: $error');
      _showError('Não foi possível concluir a operação.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, this.initial});

  final String title;
  final String? initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial ?? '');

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
