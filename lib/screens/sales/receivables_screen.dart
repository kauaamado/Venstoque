import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/sale_provider.dart';
import '../../providers/sync_controller.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/sync_feedback.dart';
import '../../widgets/custom_search_bar.dart';
import '../../widgets/sync_status_button.dart';
import 'receivable_detail_screen.dart';

class _ReceivableRow {
  const _ReceivableRow({
    required this.raw,
    required this.customerName,
    required this.description,
    required this.dueDate,
    required this.value,
  });

  final Map<String, dynamic> raw;
  final String customerName;
  final String description;
  final DateTime dueDate;
  final double value;
}

class ReceivablesScreen extends StatefulWidget {
  const ReceivablesScreen({super.key});

  @override
  State<ReceivablesScreen> createState() => _ReceivablesScreenState();
}

class _ReceivablesScreenState extends State<ReceivablesScreen> {
  String? _selectedFilter;
  String _searchQuery = '';

  List<Map<String, dynamic>>? _cachedSource;
  String _cachedQuery = '';
  String? _cachedFilter;
  List<_ReceivableRow> _cachedRows = const [];

  static const _filterOptions = [
    'Valor Pendente (Crescente)',
    'Valor Pendente (Decrescente)',
    'Data de Vencimento (Mais Próxima)',
    'Data de Vencimento (Mais Distante)',
  ];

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

  List<_ReceivableRow> _computeRows(List<Map<String, dynamic>> source) {
    if (identical(_cachedSource, source) &&
        _cachedQuery == _searchQuery &&
        _cachedFilter == _selectedFilter) {
      return _cachedRows;
    }

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final rows = <_ReceivableRow>[];
    for (final item in source) {
      final customerName = _customerName(item);
      if (normalizedQuery.isNotEmpty &&
          !customerName.toLowerCase().contains(normalizedQuery)) {
        continue;
      }
      rows.add(
        _ReceivableRow(
          raw: item,
          customerName: customerName,
          description: _productNames(item),
          dueDate: DateTime.parse(item['data_vencimento'].toString()),
          value: (item['valor'] as num?)?.toDouble() ?? 0,
        ),
      );
    }

    switch (_selectedFilter) {
      case 'Valor Pendente (Crescente)':
        rows.sort((a, b) => a.value.compareTo(b.value));
      case 'Valor Pendente (Decrescente)':
        rows.sort((a, b) => b.value.compareTo(a.value));
      case 'Data de Vencimento (Mais Distante)':
        rows.sort((a, b) => b.dueDate.compareTo(a.dueDate));
      default:
        rows.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    }

    _cachedSource = source;
    _cachedQuery = _searchQuery;
    _cachedFilter = _selectedFilter;
    _cachedRows = rows;
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaleProvider>();
    final rows = _computeRows(provider.receivables);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contas a Receber'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: const [SyncStatusButton()],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshSales,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomSearchBar(
                        hintText: 'Buscar conta pelo nome do cliente...',
                        debounceDuration: const Duration(milliseconds: 220),
                        onChanged: (value) {
                          setState(() => _searchQuery = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Filtrar Contas',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _filterOptions.contains(_selectedFilter)
                            ? _selectedFilter
                            : null,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                        ),
                        items: _filterOptions
                            .map(
                              (filter) => DropdownMenuItem(
                                value: filter,
                                child: Text(filter),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedFilter = value);
                        },
                        isExpanded: true,
                        hint: const Text('Ordenar por'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: provider.isLoading && provider.receivables.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(
                              height: 300,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          ],
                        )
                      : rows.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(
                                  height: 260,
                                  child: Center(
                                    child: Text(
                                      'Nenhuma conta a receber.',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              itemCount: rows.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                return _buildReceivableCard(
                                  context,
                                  rows[index],
                                  today,
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReceivableCard(
    BuildContext context,
    _ReceivableRow row,
    DateTime today,
  ) {
    final dueDay = DateTime(
      row.dueDate.year,
      row.dueDate.month,
      row.dueDate.day,
    );
    final isOverdue = dueDay.isBefore(today);

    return RepaintBoundary(
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isOverdue
                ? AppColors.warning.withValues(alpha: 0.45)
                : Colors.grey.shade800,
          ),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReceivableDetailScreen(installment: row.raw),
              ),
            );
          },
          title: Text(
            row.customerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.description,
                  style: TextStyle(color: Colors.grey.shade300, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Vence em: ${AppFormatters.formatDate(row.dueDate)}',
                  style: TextStyle(
                    color: isOverdue ? AppColors.warning : Colors.grey.shade500,
                    fontSize: 12,
                    fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppFormatters.formatCurrency(row.value),
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  String _customerName(Map<String, dynamic> item) {
    final sale = item['vendas'] as Map<String, dynamic>?;
    final customer = sale?['clientes'] as Map<String, dynamic>?;
    final name = customer?['nome']?.toString() ?? '';
    return name.isNotEmpty ? name : 'Cliente não informado';
  }

  String _productNames(Map<String, dynamic> item) {
    final sale = item['vendas'] as Map<String, dynamic>?;
    final items = sale?['itens_venda'] as List? ?? const [];
    final names = items.map((rawItem) {
      final saleItem = rawItem as Map<String, dynamic>;
      final product = saleItem['produtos'] as Map<String, dynamic>?;
      return product?['nome']?.toString() ?? 'Produto excluído';
    });
    return names.isEmpty ? 'Produto não especificado' : names.join(', ');
  }
}
