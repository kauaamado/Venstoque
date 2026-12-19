import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/sale_provider.dart';
import '../../providers/sync_controller.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/sync_feedback.dart';
import '../../widgets/sync_status_button.dart';
import 'remote_history_screen.dart';
import 'sale_exchange_screen.dart';

class _MonthBucket {
  const _MonthBucket({
    required this.monthKey,
    required this.monthTitle,
    required this.totals,
    required this.events,
  });

  final DateTime monthKey;
  final String monthTitle;
  final Map<String, double> totals;
  final List<Map<String, dynamic>> events;
}

sealed class _HistoryRow {
  const _HistoryRow();
}

class _MonthHeaderRow extends _HistoryRow {
  const _MonthHeaderRow(this.bucket);
  final _MonthBucket bucket;
}

class _SaleEventRow extends _HistoryRow {
  const _SaleEventRow(this.event);
  final Map<String, dynamic> event;
}

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final Set<DateTime> _expandedMonths = <DateTime>{};

  List<Map<String, dynamic>>? _cachedHistory;
  List<_MonthBucket> _cachedBuckets = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SaleProvider>().loadSales();
    });
  }

  Future<void> _refreshSales() async {
    final report = await context.read<SyncController>().refreshSales();
    if (!mounted) return;
    await context.read<SaleProvider>().loadSales();
    if (!mounted) return;
    showSyncFeedback(context, report);
  }

  List<_MonthBucket> _getBuckets(List<Map<String, dynamic>> history) {
    if (identical(_cachedHistory, history)) {
      return _cachedBuckets;
    }

    final groupedData = <DateTime, List<Map<String, dynamic>>>{};
    final monthTotals = <DateTime, Map<String, double>>{};
    _groupHistory(history, groupedData, monthTotals);

    final sortedMonths = groupedData.keys.toList()
      ..sort((first, second) => second.compareTo(first));

    final buckets = sortedMonths.map((monthKey) {
      final events = groupedData[monthKey]!
        ..sort(
          (first, second) =>
              (second['data'] as DateTime).compareTo(first['data'] as DateTime),
        );
      return _MonthBucket(
        monthKey: monthKey,
        monthTitle: AppFormatters.formatMonthYear(monthKey).toUpperCase(),
        totals: monthTotals[monthKey]!,
        events: events,
      );
    }).toList(growable: false);

    _cachedHistory = history;
    _cachedBuckets = buckets;
    return buckets;
  }

  List<_HistoryRow> _buildVisibleRows(List<_MonthBucket> buckets) {
    final rows = <_HistoryRow>[];
    for (final bucket in buckets) {
      rows.add(_MonthHeaderRow(bucket));
      if (_expandedMonths.contains(bucket.monthKey)) {
        for (final event in bucket.events) {
          rows.add(_SaleEventRow(event));
        }
      }
    }
    return rows;
  }

  void _toggleMonth(DateTime monthKey) {
    setState(() {
      if (!_expandedMonths.remove(monthKey)) {
        _expandedMonths.add(monthKey);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaleProvider>();
    final buckets = _getBuckets(provider.salesHistory);
    final rows = _buildVisibleRows(buckets);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Vendas (últimos 12 meses)'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          const SyncStatusButton(),
          IconButton(
            tooltip: 'Consultar histórico anterior',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RemoteHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.cloud_download_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshSales,
        child: provider.isLoading && provider.salesHistory.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 400,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : buckets.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(
                        height: 300,
                        child: Center(
                          child: Text(
                            'Nenhuma venda registrada.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: rows.length,
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          return switch (row) {
                            _MonthHeaderRow(:final bucket) =>
                              _buildMonthHeader(bucket),
                            _SaleEventRow(:final event) =>
                              RepaintBoundary(child: _buildEventTile(event)),
                          };
                        },
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildMonthHeader(_MonthBucket bucket) {
    final isExpanded = _expandedMonths.contains(bucket.monthKey);
    final totals = bucket.totals;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade800),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bucket.monthTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 2,
                    children: [
                      _monthlyMetric(
                        'Total',
                        totals['venda'] ?? 0,
                        Colors.white70,
                      ),
                      _monthlyMetric(
                        'Lucro',
                        totals['lucro'] ?? 0,
                        Colors.greenAccent,
                      ),
                      _monthlyMetric(
                        'Pendente',
                        totals['pendente'] ?? 0,
                        Colors.orangeAccent,
                      ),
                      if ((totals['legado'] ?? 0) > 0)
                        const Text(
                          'Lucro não inclui vendas do sistema antigo',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isExpanded ? 'Recolher mês' : 'Expandir mês',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _toggleMonth(bucket.monthKey),
              icon: Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _groupHistory(
    List<Map<String, dynamic>> sales,
    Map<DateTime, List<Map<String, dynamic>>> grouped,
    Map<DateTime, Map<String, double>> totals,
  ) {
    for (final sale in sales) {
      final paymentType = sale['tipo_pagamento']?.toString() ?? '';
      final customer =
          (sale['clientes'] as Map<String, dynamic>?)?['nome']?.toString() ??
              'Cliente não informado';
      final saleDate = DateTime.parse(sale['data_venda'].toString());
      final items = (sale['itens_venda'] as List?) ?? const [];
      final installments = (sale['parcelas'] as List?) ?? const [];
      // Vendas do sistema antigo não têm custo conhecido: não entram no lucro.
      final isLegacy = sale['legacy_id'] != null;
      var totalCost = 0.0;
      final productDescriptions = <String>[];

      for (final rawItem in items) {
        final item = rawItem as Map<String, dynamic>;
        final quantity = (item['quantidade'] as num?)?.toInt() ?? 0;
        final unitCost = (item['custo_unitario'] as num?)?.toDouble() ?? 0;
        final product = item['produtos'] as Map<String, dynamic>?;
        totalCost += unitCost * quantity;
        productDescriptions.add(
          '${quantity}x ${product?['nome'] ?? 'Produto excluído'} '
          '(${AppFormatters.formatDate(saleDate)})',
        );
      }

      if (paymentType == 'a_vista' || installments.isEmpty) {
        final value = (sale['valor_total'] as num?)?.toDouble() ?? 0;
        _addEvent(
          grouped,
          totals,
          saleDate,
          value,
          isLegacy ? 0 : value - totalCost,
          customer,
          productDescriptions.join(', '),
          paymentType == 'a_vista' ? 'À Vista' : 'Sem parcelas',
          isPending: false,
          isLegacy: isLegacy,
          sale: sale,
        );
        continue;
      }

      for (final rawInstallment in installments) {
        final installment = rawInstallment as Map<String, dynamic>;
        final value = (installment['valor'] as num?)?.toDouble() ?? 0;
        final date = DateTime.parse(
          installment['data_vencimento'].toString(),
        );
        _addEvent(
          grouped,
          totals,
          date,
          value,
          isLegacy ? 0 : value - totalCost / installments.length,
          customer,
          productDescriptions.join(', '),
          'Parcelado (P: ${installment['numero_parcela']}/${installments.length})',
          isPending: installment['status']?.toString() != 'pago' &&
              installment['status']?.toString() != 'cancelada',
          isLegacy: isLegacy,
          sale: sale,
        );
      }
    }
  }

  void _addEvent(
    Map<DateTime, List<Map<String, dynamic>>> grouped,
    Map<DateTime, Map<String, double>> totals,
    DateTime date,
    double value,
    double profit,
    String customer,
    String products,
    String payment, {
    required bool isPending,
    bool isLegacy = false,
    Map<String, dynamic>? sale,
  }) {
    final monthKey = DateTime(date.year, date.month);
    final status = sale?['status']?.toString() ?? 'concluida';
    grouped.putIfAbsent(monthKey, () => []).add({
      'comprador': customer,
      'produtos': products,
      'pagamento': payment,
      'valor': value,
      'data': date,
      'status': status,
      'sale': sale,
    });
    if (status == 'cancelada') return;
    final month = totals.putIfAbsent(
      monthKey,
      () => {'venda': 0, 'lucro': 0, 'pendente': 0},
    );
    month['venda'] = (month['venda'] ?? 0) + value;
    month['lucro'] = (month['lucro'] ?? 0) + profit;
    if (isPending) {
      month['pendente'] = (month['pendente'] ?? 0) + value;
    }
    if (isLegacy) {
      month['legado'] = 1;
    }
  }

  Widget _monthlyMetric(String label, double value, Color color) {
    return Text(
      '$label: ${AppFormatters.formatCurrency(value)}',
      style: TextStyle(
        fontSize: 12,
        color: color,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildEventTile(Map<String, dynamic> event) {
    final sale = event['sale'] as Map<String, dynamic>?;
    final status = event['status']?.toString() ?? 'concluida';
    final isCanceled = status == 'cancelada';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Row(
        children: [
          Expanded(
            child: Text(
              event['comprador'].toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                decoration: isCanceled ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (status == 'com_troca')
            const Chip(
              label: Text('COM TROCA', style: TextStyle(fontSize: 10)),
              visualDensity: VisualDensity.compact,
            )
          else if (isCanceled)
            const Chip(
              label: Text('CANCELADA', style: TextStyle(fontSize: 10)),
              backgroundColor: AppColors.error,
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            event['produtos'].toString(),
            style: TextStyle(color: Colors.grey.shade300, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            '${event['pagamento']}  •  '
            '${AppFormatters.formatDate(event['data'] as DateTime)}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppFormatters.formatCurrency((event['valor'] as num).toDouble()),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isCanceled ? Colors.grey : Colors.greenAccent,
            ),
          ),
          if (sale != null && !isCanceled)
            PopupMenuButton<String>(
              onSelected: (action) => _handleSaleAction(action, sale),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'exchange', child: Text('Trocar item')),
                PopupMenuItem(value: 'edit', child: Text('Editar dados')),
                PopupMenuItem(value: 'cancel', child: Text('Cancelar venda')),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _handleSaleAction(
    String action,
    Map<String, dynamic> sale,
  ) async {
    if (action == 'exchange') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SaleExchangeScreen(sale: sale),
        ),
      );
      return;
    }
    if (action == 'edit') {
      await _showEditMetadataDialog(sale);
      return;
    }
    if (action == 'cancel') {
      await _showCancelSaleDialog(sale);
    }
  }

  Future<void> _showEditMetadataDialog(Map<String, dynamic> sale) async {
    var paymentType = sale['tipo_pagamento']?.toString() ?? 'a_vista';
    final obsController = TextEditingController(
      text: sale['observacoes']?.toString() ?? '',
    );
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar dados da venda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue:
                  const ['a_vista', 'parcelado', 'fiado'].contains(paymentType)
                      ? paymentType
                      : 'a_vista',
              decoration:
                  const InputDecoration(labelText: 'Forma de pagamento'),
              items: const [
                DropdownMenuItem(value: 'a_vista', child: Text('À Vista')),
                DropdownMenuItem(value: 'parcelado', child: Text('Parcelado')),
                DropdownMenuItem(value: 'fiado', child: Text('Fiado')),
              ],
              onChanged: (value) {
                if (value != null) paymentType = value;
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: obsController,
              decoration: const InputDecoration(labelText: 'Observações'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Motivo da edição (obrigatório)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final reason = reasonController.text.trim();
      if (reason.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Informe o motivo da edição.'),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        try {
          await context.read<SaleProvider>().editSaleMetadata(
                saleLocalId: sale['local_id'].toString(),
                tipoPagamento: paymentType,
                observacoes: obsController.text.trim(),
                motivo: reason,
              );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Venda atualizada com sucesso.'),
              backgroundColor: AppColors.primary,
            ),
          );
        } catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao editar venda: $error'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }

    obsController.dispose();
    reasonController.dispose();
  }

  Future<void> _showCancelSaleDialog(Map<String, dynamic> sale) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancelar venda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O estoque dos itens será estornado e as parcelas pendentes serão canceladas.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Motivo do cancelamento (obrigatório)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar cancelamento'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final reason = reasonController.text.trim();
      if (reason.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Informe o motivo do cancelamento.'),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        try {
          await context.read<SaleProvider>().cancelSale(
                saleLocalId: sale['local_id'].toString(),
                motivo: reason,
              );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Venda cancelada com sucesso.'),
              backgroundColor: AppColors.primary,
            ),
          );
        } catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao cancelar venda: $error'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }

    reasonController.dispose();
  }
}
