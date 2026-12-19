import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/produto_model.dart';
import '../../providers/sale_provider.dart';
import '../../providers/stock_provider.dart';
import '../../utils/constants.dart';
import '../../utils/exchange_calculator.dart';
import '../../utils/formatters.dart';
import '../../utils/money_cents.dart';

class SaleExchangeScreen extends StatefulWidget {
  const SaleExchangeScreen({super.key, required this.sale});

  final Map<String, dynamic> sale;

  @override
  State<SaleExchangeScreen> createState() => _SaleExchangeScreenState();
}

class _SaleExchangeScreenState extends State<SaleExchangeScreen> {
  final _reasonController = TextEditingController();
  final Map<String, int> _returnedQty = {};
  final Map<String, String> _returnedCondition = {};
  final Map<String, int> _newQty = {};
  String _positiveSettlement = 'pagamento_avista';
  String _positiveMethod = 'pix';
  String _negativeSettlement = 'abatimento_parcelas';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _saleItems =>
      ((widget.sale['itens_venda'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  List<OpenInstallment> get _openInstallments {
    final raw = (widget.sale['parcelas'] as List?) ?? const [];
    final result = <OpenInstallment>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      if (entry['status']?.toString() != 'pendente') continue;
      result.add(
        OpenInstallment(
          id: entry['local_id']?.toString() ?? '',
          numeroParcela: (entry['numero_parcela'] as num?)?.toInt() ?? 0,
          valorCents:
              MoneyCents.fromDouble((entry['valor'] as num?)?.toDouble() ?? 0),
        ),
      );
    }
    return result;
  }

  ExchangeSummary? _computeSummary(List<ProdutoModel> products) {
    try {
      final returnedLines = <ExchangeLine>[];
      for (final item in _saleItems) {
        final productMap = item['produtos'] as Map<String, dynamic>?;
        final pid = productMap?['local_id']?.toString() ?? '';
        final qty = _returnedQty[pid] ?? 0;
        if (pid.isEmpty || qty <= 0) continue;
        final soldQty = (item['quantidade'] as num?)?.toInt() ?? 0;
        returnedLines.add(
          ExchangeLine(
            produtoId: pid,
            quantidade: qty,
            valorUnitarioCents: MoneyCents.fromDouble(
              (item['preco_unitario'] as num?)?.toDouble() ?? 0,
            ),
            custoUnitarioSnapshotCents: MoneyCents.fromDouble(
              (item['custo_unitario_snapshot'] as num?)?.toDouble() ??
                  (item['custo_unitario'] as num?)?.toDouble() ??
                  0,
            ),
            condicao: _returnedCondition[pid] ?? 'bom_estado',
            maxReturnableQuantity: soldQty,
          ),
        );
      }

      final newLines = <ExchangeLine>[];
      final byId = {
        for (final p in products)
          if (p.localId != null) p.localId!: p,
      };
      for (final entry in _newQty.entries) {
        if (entry.value <= 0) continue;
        final product = byId[entry.key];
        if (product == null) continue;
        newLines.add(
          ExchangeLine(
            produtoId: entry.key,
            quantidade: entry.value,
            valorUnitarioCents: MoneyCents.fromDouble(product.valorVenda),
            custoUnitarioSnapshotCents:
                MoneyCents.fromDouble(product.precoCusto),
          ),
        );
      }

      return ExchangeCalculator.evaluate(
        returnedItems: returnedLines,
        newItems: newLines,
        openInstallments: _openInstallments,
        negativePreference: _negativeSettlement,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _submit(List<ProdutoModel> products) async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      _showSnack('Informe o motivo da troca.', AppColors.error);
      return;
    }

    final returnedInputs = <SaleExchangeItemInput>[];
    for (final entry in _returnedQty.entries) {
      if (entry.value <= 0) continue;
      returnedInputs.add(
        SaleExchangeItemInput(
          produtoLocalId: entry.key,
          quantidade: entry.value,
          condicao: _returnedCondition[entry.key] ?? 'bom_estado',
        ),
      );
    }

    final newInputs = <SaleExchangeItemInput>[];
    for (final entry in _newQty.entries) {
      if (entry.value <= 0) continue;
      newInputs.add(
        SaleExchangeItemInput(
          produtoLocalId: entry.key,
          quantidade: entry.value,
        ),
      );
    }

    if (returnedInputs.isEmpty && newInputs.isEmpty) {
      _showSnack(
        'Selecione ao menos um item devolvido ou substituto.',
        AppColors.error,
      );
      return;
    }

    final summary = _computeSummary(products);
    if (summary == null) {
      _showSnack('Revise as quantidades selecionadas.', AppColors.error);
      return;
    }

    final tipoAcerto = switch (summary.differenceCents.cents) {
      > 0 => _positiveSettlement,
      < 0 => _negativeSettlement,
      _ => 'sem_diferenca',
    };

    setState(() => _submitting = true);
    try {
      await context.read<SaleProvider>().registerSaleExchange(
            saleLocalId: widget.sale['local_id'].toString(),
            returnedItems: returnedInputs,
            newItems: newInputs,
            tipoAcerto: tipoAcerto,
            formaPagamentoAcerto:
                tipoAcerto == 'pagamento_avista' ? _positiveMethod : null,
            motivo: reason,
          );
      if (!mounted) return;
      _showSnack('Troca registrada com sucesso.', AppColors.primary);
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      _showSnack('Erro ao registrar troca: $error', AppColors.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<StockProvider>().products;
    final summary = _computeSummary(products);
    final diffCents = summary?.differenceCents.cents ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Troca'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '1. Itens devolvidos',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final item in _saleItems) _buildReturnedTile(item),
          const SizedBox(height: 16),
          const Text(
            '2. Itens substitutos',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final product in products) _buildNewProductTile(product),
          const SizedBox(height: 16),
          if (summary != null) _buildSummaryCard(summary),
          if (diffCents > 0) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _positiveSettlement,
              decoration: const InputDecoration(
                labelText: 'Acerto da diferença positiva',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'pagamento_avista',
                  child: Text('Pagar agora (à vista / PIX / cartão)'),
                ),
                DropdownMenuItem(
                  value: 'nova_parcela',
                  child: Text('Gerar nova parcela no crediário'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _positiveSettlement = value);
              },
            ),
            if (_positiveSettlement == 'pagamento_avista') ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _positiveMethod,
                decoration: const InputDecoration(
                  labelText: 'Forma de pagamento',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'pix', child: Text('PIX')),
                  DropdownMenuItem(value: 'dinheiro', child: Text('Dinheiro')),
                  DropdownMenuItem(value: 'cartao', child: Text('Cartão')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _positiveMethod = value);
                },
              ),
            ],
          ],
          if (diffCents < 0) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _negativeSettlement,
              decoration: const InputDecoration(
                labelText: 'Acerto da diferença negativa',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'abatimento_parcelas',
                  child: Text('Abater últimas parcelas em aberto'),
                ),
                DropdownMenuItem(
                  value: 'credito_loja',
                  child: Text('Gerar crédito para o cliente'),
                ),
                DropdownMenuItem(
                  value: 'estorno_dinheiro',
                  child: Text('Estorno em dinheiro / PIX'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _negativeSettlement = value);
              },
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Motivo da troca (obrigatório)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submitting ? null : () => _submit(products),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.swap_horiz),
            label: const Text('Confirmar troca'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnedTile(Map<String, dynamic> item) {
    final productMap = item['produtos'] as Map<String, dynamic>?;
    final pid = productMap?['local_id']?.toString() ?? '';
    final name = productMap?['nome']?.toString() ?? 'Produto';
    final soldQty = (item['quantidade'] as num?)?.toInt() ?? 0;
    final price = (item['preco_unitario'] as num?)?.toDouble() ?? 0;
    final selectedQty = _returnedQty[pid] ?? 0;
    final condition = _returnedCondition[pid] ?? 'bom_estado';

    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$name (${AppFormatters.formatCurrency(price)})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: selectedQty > 0
                      ? () =>
                          setState(() => _returnedQty[pid] = selectedQty - 1)
                      : null,
                ),
                Text('$selectedQty/$soldQty'),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: selectedQty < soldQty
                      ? () =>
                          setState(() => _returnedQty[pid] = selectedQty + 1)
                      : null,
                ),
              ],
            ),
            if (selectedQty > 0)
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'bom_estado',
                    label: Text('Bom estado'),
                  ),
                  ButtonSegment(
                    value: 'avaria',
                    label: Text('Avaria/Defeito'),
                  ),
                ],
                selected: {condition},
                onSelectionChanged: (values) {
                  setState(() => _returnedCondition[pid] = values.first);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewProductTile(ProdutoModel product) {
    final pid = product.localId ?? '';
    final selectedQty = _newQty[pid] ?? 0;

    return Card(
      color: AppColors.surface,
      child: ListTile(
        title: Text(product.nome),
        subtitle: Text(
          'Estoque: ${product.quantidadeEstoque} • '
          '${AppFormatters.formatCurrency(product.valorVenda)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: selectedQty > 0
                  ? () => setState(() => _newQty[pid] = selectedQty - 1)
                  : null,
            ),
            Text('$selectedQty'),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: selectedQty < product.quantidadeEstoque
                  ? () => setState(() => _newQty[pid] = selectedQty + 1)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ExchangeSummary summary) {
    final diff = summary.differenceCents;
    final diffColor = diff.cents > 0
        ? AppColors.warning
        : (diff.cents < 0 ? AppColors.primary : Colors.white70);

    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumo financeiro',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              'Valor devolvido: ${AppFormatters.formatCurrency(summary.returnedTotalCents.toDouble())}',
            ),
            Text(
              'Valor novos itens: ${AppFormatters.formatCurrency(summary.newTotalCents.toDouble())}',
            ),
            const Divider(height: 16),
            Text(
              'Diferença: ${diff.cents > 0 ? '+' : ''}${AppFormatters.formatCurrency(diff.toDouble())}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: diffColor,
              ),
            ),
            if (summary.remainingCreditOrRefundCents.cents > 0)
              Text(
                'Crédito/estorno restante: '
                '${AppFormatters.formatCurrency(summary.remainingCreditOrRefundCents.toDouble())}',
                style: const TextStyle(color: AppColors.primary, fontSize: 13),
              ),
          ],
        ),
      ),
    );
  }
}
