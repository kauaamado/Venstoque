import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/sale_provider.dart';
import '../../providers/store_name_provider.dart';
import '../../utils/collection_message.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/money_cents.dart';
import '../../utils/pricing_rules.dart';

class ReceivableDetailScreen extends StatefulWidget {
  const ReceivableDetailScreen({
    super.key,
    required this.installment,
  });

  final Map<String, dynamic> installment;

  @override
  State<ReceivableDetailScreen> createState() => _ReceivableDetailScreenState();
}

class _ReceivableDetailScreenState extends State<ReceivableDetailScreen> {
  bool _isSubmitting = false;

  Map<String, dynamic> _customerMap(Map<String, dynamic> item) {
    final sale = item['vendas'] as Map<String, dynamic>?;
    return sale?['clientes'] as Map<String, dynamic>? ?? const {};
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

  @override
  Widget build(BuildContext context) {
    final item = widget.installment;
    final customer = _customerMap(item);
    final customerName = customer['nome']?.toString().isNotEmpty == true
        ? customer['nome'].toString()
        : 'Cliente não informado';
    final phone = customer['celular']?.toString() ?? '';
    final description = _productNames(item);
    final installmentNumber = (item['numero_parcela'] as num?)?.toInt() ?? 1;
    final dueDate = DateTime.parse(item['data_vencimento'].toString());
    final valueCents =
        MoneyCents.fromDouble((item['valor'] as num?)?.toDouble() ?? 0);
    final value = valueCents.toDouble();
    final penaltyCents = InstallmentPenaltyCalculator.calculateLatePenalty(
      principal: valueCents,
      dueDate: dueDate,
      referenceDate: DateTime.now(),
    );

    final saleId = item['venda_id'].toString();
    final provider = context.watch<SaleProvider>();
    final totalPendingCents = provider.receivables
        .where((i) => i['venda_id'].toString() == saleId)
        .fold<MoneyCents>(
          MoneyCents.zero,
          (sum, i) =>
              sum +
              MoneyCents.fromDouble((i['valor'] as num?)?.toDouble() ?? 0),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Parcela'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade800),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                customerName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Parcela $installmentNumber',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (phone.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            phone,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const Divider(height: 24),
                        const Text(
                          'Descrição',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Vencimento',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppFormatters.formatDate(dueDate),
                                  style: TextStyle(
                                    color: penaltyCents.cents > 0
                                        ? AppColors.warning
                                        : Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Valor desta parcela',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppFormatters.formatCurrency(value),
                                  style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (penaltyCents.cents > 0) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.warning.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              'Parcela vencida • Multa máx. CDC (2%): ${AppFormatters.formatCurrency(penaltyCents.toDouble())}',
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                        if (totalPendingCents.cents > valueCents.cents) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Total pendente nesta compra: ${AppFormatters.formatCurrency(totalPendingCents.toDouble())}',
                            style: const TextStyle(
                              color: Colors.orangeAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed:
                      _isSubmitting ? null : () => _chargeInstallment(item),
                  icon: const Icon(Icons.message, color: Colors.tealAccent),
                  label: const Text('Cobrar no WhatsApp'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.teal),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : () => _showPaymentDialog(
                            item,
                            totalPendingCents.toDouble(),
                          ),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Quitar'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _chargeInstallment(Map<String, dynamic> item) async {
    final customer = _customerMap(item);
    final storeNames = context.read<StoreNameProvider>();
    try {
      final storeName = await storeNames.load();
      final message = buildCollectionMessage(
        customerName: customer['nome']?.toString() ?? '',
        installmentNumber: (item['numero_parcela'] as num?)?.toInt() ?? 1,
        value: (item['valor'] as num?)?.toDouble() ?? 0,
        dueDate: DateTime.parse(item['data_vencimento'].toString()),
        storeName: storeName,
      );
      await WhatsAppHelper.sendMessage(
        customer['celular']?.toString() ?? '',
        message,
      );
    } on WhatsAppException catch (error) {
      _showError(error.message);
    } catch (error) {
      debugPrint('Erro inesperado ao cobrar parcela: $error');
      _showError('Não foi possível abrir o WhatsApp.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showPaymentDialog(Map<String, dynamic> item, double totalPending) {
    final saleId = item['venda_id'].toString();
    final installmentId = item['local_id'].toString();
    final value = (item['valor'] as num?)?.toDouble() ?? 0;
    final installmentNumber = (item['numero_parcela'] as num?)?.toInt() ?? 1;
    final customerName = _customerMap(item)['nome']?.toString() ?? '-';
    final pendingCount = context
        .read<SaleProvider>()
        .receivables
        .where((i) => i['venda_id'].toString() == saleId)
        .length;
    final hasOtherInstallments = totalPending > value || pendingCount > 1;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Opções de Pagamento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Cliente: $customerName'),
            Text(
              'Produto: ${_productNames(item)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Parcela $installmentNumber: ${AppFormatters.formatCurrency(value)}',
            ),
            if (hasOtherInstallments)
              Text(
                'Total pendente ($pendingCount parcelas): ${AppFormatters.formatCurrency(totalPending)}',
                style: const TextStyle(color: Colors.orangeAccent),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _settleInstallment(installmentId);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Quitar parcela'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showPartialPaymentDialog(installmentId, value);
              },
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Pagamento parcial'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            if (hasOtherInstallments) ...[
              const Divider(height: 24),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _confirmSettleSaleDialog(
                    saleId: saleId,
                    customerName: customerName,
                    pendingCount: pendingCount,
                    totalPending: totalPending,
                  );
                },
                icon: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warning,
                  size: 18,
                ),
                label: const Text('Quitar compra toda'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.warning,
                  minimumSize: const Size.fromHeight(44),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _confirmSettleSaleDialog({
    required String saleId,
    required String customerName,
    required int pendingCount,
    required double totalPending,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar quitação total'),
        content: Text(
          'Você está prestes a quitar TODAS as $pendingCount parcelas pendentes '
          'de $customerName, no valor total de '
          '${AppFormatters.formatCurrency(totalPending)}.\n\n'
          'Deseja realmente quitar a compra inteira?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _settleSale(saleId);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.black,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showPartialPaymentDialog(String installmentId, double totalValue) {
    final controller = TextEditingController();
    final totalCents = MoneyCents.fromDouble(totalValue);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pagamento Parcial'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Valor recebido'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final paidCents = MoneyCents.tryParseReais(controller.text);
              if (paidCents == null || paidCents.cents <= 0) return;
              Navigator.pop(dialogContext);
              if (paidCents.cents >= totalCents.cents) {
                _settleInstallment(installmentId);
              } else {
                _payPartial(installmentId, (totalCents - paidCents).toDouble());
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  Future<void> _payPartial(String installmentId, double remaining) async {
    await _runPayment(
      () => context
          .read<SaleProvider>()
          .payPartialParcel(installmentId, remaining),
      'Pagamento parcial registrado.',
      closeAfter: true,
    );
  }

  Future<void> _settleInstallment(String installmentId) async {
    await _runPayment(
      () => context.read<SaleProvider>().markParcelAsPaid(installmentId),
      'Parcela quitada com sucesso.',
      closeAfter: true,
    );
  }

  Future<void> _settleSale(String saleId) async {
    await _runPayment(
      () => context.read<SaleProvider>().markAllParcelsAsPaid(saleId),
      'Compra quitada com sucesso.',
      closeAfter: true,
    );
  }

  Future<void> _runPayment(
    Future<void> Function() operation,
    String successMessage, {
    bool closeAfter = false,
  }) async {
    setState(() => _isSubmitting = true);
    try {
      await operation();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: Colors.green,
        ),
      );
      if (closeAfter) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao registrar pagamento: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
