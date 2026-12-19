import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../../models/produto_model.dart';
import '../../models/venda_model.dart';
import '../../providers/sale_provider.dart';
import '../../providers/stock_provider.dart';
import '../../providers/sync_controller.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/sync_feedback.dart';
import '../../widgets/account_menu_button.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/sync_status_button.dart';
import '../sales/sale_history_screen.dart';
import '../sales/remote_history_screen.dart';

class _DashboardStats {
  const _DashboardStats({
    required this.totalVendido12m,
    required this.totalReceber,
    required this.categoryEntries,
    required this.totalItensEstoque,
  });

  final double totalVendido12m;
  final double totalReceber;
  final List<MapEntry<String, int>> categoryEntries;
  final int totalItensEstoque;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<VendaModel>? _cachedSales;
  List<Map<String, dynamic>>? _cachedReceivables;
  List<ProdutoModel>? _cachedProducts;
  _DashboardStats? _cachedStats;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStats());
  }

  Future<void> _loadStats() async {
    try {
      await Future.wait([
        context.read<SaleProvider>().loadSales(),
        context.read<StockProvider>().loadProducts(),
      ]);
    } catch (error, stackTrace) {
      debugPrint('Erro ao carregar dados locais do dashboard: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _refreshDashboard() async {
    final report = await context.read<SyncController>().syncNow();
    if (!mounted) return;
    await _loadStats();
    if (!mounted) return;
    showSyncFeedback(context, report);
  }

  _DashboardStats _computeStats(
    List<VendaModel> salesList,
    List<Map<String, dynamic>> receivablesList,
    List<ProdutoModel> productsList,
  ) {
    final existing = _cachedStats;
    if (existing != null &&
        identical(_cachedSales, salesList) &&
        identical(_cachedReceivables, receivablesList) &&
        identical(_cachedProducts, productsList)) {
      return existing;
    }

    final now = DateTime.now();
    final twelveMonthsAgo = DateTime(now.year - 1, now.month, now.day);
    final totalVendido12m = salesList
        .where(
          (sale) =>
              sale.status != 'cancelada' &&
              !sale.dataVenda.isBefore(twelveMonthsAgo) &&
              !sale.dataVenda.isAfter(now),
        )
        .fold<double>(0, (total, sale) => total + sale.valorTotal);

    final totalReceber = receivablesList.fold<double>(
      0,
      (total, installment) =>
          total + ((installment['valor'] as num?)?.toDouble() ?? 0),
    );

    final topCategories = <String, int>{};
    var totalItensEstoque = 0;
    for (final product in productsList) {
      if (product.quantidadeEstoque <= 0) continue;
      final category = product.categoria.isEmpty ? 'Outros' : product.categoria;
      topCategories[category] =
          (topCategories[category] ?? 0) + product.quantidadeEstoque;
      totalItensEstoque += product.quantidadeEstoque;
    }

    final stats = _DashboardStats(
      totalVendido12m: totalVendido12m,
      totalReceber: totalReceber,
      categoryEntries: topCategories.entries.toList(growable: false),
      totalItensEstoque: totalItensEstoque,
    );

    _cachedSales = salesList;
    _cachedReceivables = receivablesList;
    _cachedProducts = productsList;
    _cachedStats = stats;
    return stats;
  }

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<SaleProvider>();
    final stock = context.watch<StockProvider>();
    final stats = _computeStats(sales.sales, sales.receivables, stock.products);
    final categoryEntries = stats.categoryEntries;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Venstoque',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: const [SyncStatusButton(), AccountMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Visão Geral',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount =
                          constraints.maxWidth >= 600 ? 2 : 2;
                      final aspectRatio =
                          constraints.maxWidth >= 600 ? 1.8 : 1.05;
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: aspectRatio,
                        children: [
                          SummaryCard(
                            title: 'Total vendido (últimos 12 meses)',
                            value: AppFormatters.formatCurrency(
                              stats.totalVendido12m,
                            ),
                            icon: Icons.attach_money,
                            color: AppColors.primary,
                          ),
                          SummaryCard(
                            title: 'Total a receber',
                            value: AppFormatters.formatCurrency(
                              stats.totalReceber,
                            ),
                            icon: Icons.account_balance_wallet,
                            color: AppColors.warning,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Distribuição do Estoque',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RepaintBoundary(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade800,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 220,
                            child: categoryEntries.isEmpty
                                ? const Center(
                                    child: Text(
                                      'Estoque zerado',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  )
                                : PieChart(
                                    PieChartData(
                                      centerSpaceRadius: 0,
                                      sectionsSpace: 1,
                                      sections: List.generate(
                                        categoryEntries.length,
                                        (index) {
                                          final entry = categoryEntries[index];
                                          final color = Colors.primaries[
                                              index % Colors.primaries.length];
                                          return PieChartSectionData(
                                            value: entry.value.toDouble(),
                                            color: color,
                                            radius: 110,
                                            showTitle: false,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 32),
                          if (categoryEntries.isNotEmpty)
                            Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: List.generate(
                                categoryEntries.length,
                                (index) {
                                  final entry = categoryEntries[index];
                                  final color = Colors.primaries[
                                      index % Colors.primaries.length];
                                  final percentage = stats.totalItensEstoque > 0
                                      ? (entry.value /
                                              stats.totalItensEstoque) *
                                          100
                                      : 0.0;

                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.rectangle,
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${entry.key} (${percentage.toStringAsFixed(1)}%)',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SalesHistoryScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.history, color: AppColors.primary),
                      label: const Text(
                        'VER HISTÓRICO DE VENDAS',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RemoteHistoryScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: const Text('Consultar histórico anterior'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
