import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/stock_provider.dart';
import '../../providers/sale_provider.dart';
import '../../models/item_venda_model.dart';
import '../../models/parcela_model.dart';
import '../../models/cliente_model.dart';
import '../../models/produto_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/product_display_formatter.dart';
import '../../widgets/custom_search_bar.dart';
import '../../widgets/sync_status_button.dart';
import '../../utils/search_helper.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  int _currentStep = 0;
  String _searchCustomerQuery = '';
  String _searchProductQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().loadCustomers();
      context.read<StockProvider>().loadProducts();
      context.read<SaleProvider>().clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final saleProvider = context.watch<SaleProvider>();
    final canContinue = switch (_currentStep) {
      0 => saleProvider.selectedCustomer != null,
      1 => saleProvider.cart.isNotEmpty,
      _ => true,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Venda'),
        actions: const [SyncStatusButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              _buildStepHeader(),
              const Divider(height: 1),
              Expanded(
                child: switch (_currentStep) {
                  0 => _buildCustomerStep(),
                  1 => _buildItemsStep(),
                  _ => _buildPaymentStep(),
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildStickyFooter(
        saleProvider: saleProvider,
        canContinue: canContinue,
      ),
    );
  }

  Widget _buildStepHeader() {
    const labels = ['1. Cliente', '2. Itens', '3. Pagamento'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: List.generate(labels.length, (index) {
          final isActive = index == _currentStep;
          final isDone = index < _currentStep;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap:
                    isDone ? () => setState(() => _currentStep = index) : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.22)
                        : isDone
                            ? Colors.green.withValues(alpha: 0.14)
                            : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive
                          ? AppColors.primary
                          : isDone
                              ? Colors.green
                              : Colors.grey.shade800,
                    ),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      color: isActive
                          ? Colors.white
                          : isDone
                              ? Colors.greenAccent
                              : Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStickyFooter({
    required SaleProvider saleProvider,
    required bool canContinue,
  }) {
    final primaryLabel = _currentStep == 2 ? 'Finalizar Venda' : 'Continuar';

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: Colors.grey.shade800)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_currentStep >= 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${saleProvider.cart.length} ${saleProvider.cart.length == 1 ? 'item' : 'itens'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'TOTAL: ${AppFormatters.formatCurrency(saleProvider.total)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                if (_currentStep > 0) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentStep--),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Text('Voltar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: canContinue
                        ? () {
                            if (_currentStep < 2) {
                              setState(() => _currentStep++);
                            } else {
                              _finalize();
                            }
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(primaryLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerStep() {
    final customers = context.watch<CustomerProvider>().customers;
    final selected = context.watch<SaleProvider>().selectedCustomer;

    final bool hasCustomerQuery = _searchCustomerQuery.trim().isNotEmpty;
    final List<ClienteModel> filteredCustomers = hasCustomerQuery
        ? SearchHelper.filterList(
            items: customers,
            query: _searchCustomerQuery,
            searchBy: (c) => c.nome,
          )
        : [
            if (selected != null) selected,
          ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selecione o Cliente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Digite o nome, toque em buscar e escolha o cliente',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          CustomSearchBar(
            hintText: 'Buscar cliente pelo nome...',
            debounceDuration: const Duration(milliseconds: 220),
            onChanged: (val) {
              setState(() {
                _searchCustomerQuery = val;
              });
            },
            onSubmitted: (val) {
              setState(() {
                _searchCustomerQuery = val;
              });
            },
          ),
          if (selected != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selecionado: ${selected.nome}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: customers.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum cliente cadastrado. Cadastre um cliente para prosseguir.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : !hasCustomerQuery && filteredCustomers.isEmpty
                    ? const Center(
                        child: Text(
                          'Digite o nome do cliente para buscar.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : filteredCustomers.isEmpty
                        ? const Center(
                            child: Text(
                              'Nenhum cliente encontrado com esse nome.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: filteredCustomers.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final c = filteredCustomers[index];
                              final isSelected = selected?.localId == c.localId;

                              return RepaintBoundary(
                                child: Material(
                                  color: AppColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.grey.shade700,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 4,
                                    ),
                                    title: Text(
                                      c.nome,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    subtitle: Text(
                                      c.referencia.isEmpty
                                          ? c.celular
                                          : c.referencia,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    trailing: isSelected
                                        ? const Icon(
                                            Icons.check_circle,
                                            color: AppColors.primary,
                                          )
                                        : null,
                                    onTap: () => context
                                        .read<SaleProvider>()
                                        .setCustomer(c),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsStep() {
    final products = context.watch<StockProvider>().products;
    final cart = context.watch<SaleProvider>().cart;

    final List<ProdutoModel> filteredProducts = SearchHelper.filterList(
      items: products,
      query: _searchProductQuery,
      searchBy: (p) => '${ProductDisplayFormatter.format(p)} ${p.nome}',
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adicionar Produto',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          CustomSearchBar(
            hintText: 'Buscar produto...',
            debounceDuration: const Duration(milliseconds: 220),
            onChanged: (val) {
              setState(() {
                _searchProductQuery = val;
              });
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            flex: 3,
            child: Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey.shade800),
              ),
              clipBehavior: Clip.antiAlias,
              child: filteredProducts.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Nenhum produto encontrado.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredProducts.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: Colors.grey.shade800),
                      itemBuilder: (context, index) {
                        final prod = filteredProducts[index];
                        return RepaintBoundary(
                          child: ListTile(
                            dense: true,
                            title: Text(
                              ProductDisplayFormatter.format(prod),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Estoque: ${prod.quantidadeEstoque}  •  ${AppFormatters.formatCurrency(prod.valorVenda)}',
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 12,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.add_shopping_cart,
                              color: Colors.green,
                            ),
                            onTap: () {
                              context.read<SaleProvider>().addToCart(prod, 1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${prod.nome} adicionado ao carrinho!',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Carrinho de Compras:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Expanded(
            flex: 2,
            child: cart.isEmpty
                ? const Center(
                    child: Text(
                      'O carrinho está vazio.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: cart.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Material(
                        color: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade700),
                        ),
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                          title: Text(
                            item.produtoNome ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            '${item.quantidade}x ${AppFormatters.formatCurrency(item.precoUnitario)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => context
                                .read<SaleProvider>()
                                .removeFromCart(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStep() {
    final saleProvider = context.watch<SaleProvider>();
    final type = saleProvider.paymentType;
    final customer = saleProvider.selectedCustomer;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (customer != null)
            Card(
              color: AppColors.surface,
              child: ListTile(
                leading: const Icon(Icons.person, color: AppColors.primary),
                title: Text(
                  customer.nome,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${saleProvider.cart.length} ${saleProvider.cart.length == 1 ? 'item' : 'itens'} • Total: ${AppFormatters.formatCurrency(saleProvider.total)}',
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Forma de Pagamento',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: type,
            onChanged: (value) {
              if (value != null) {
                context.read<SaleProvider>().setPaymentType(value);
              }
            },
            child: const Column(
              children: [
                RadioListTile(
                  title: Text('À Vista', style: TextStyle(color: Colors.white)),
                  value: 'a_vista',
                  activeColor: AppColors.primary,
                ),
                RadioListTile(
                  title: Text(
                    'Fiado / Pendente',
                    style: TextStyle(color: Colors.white),
                  ),
                  value: 'fiado',
                  activeColor: AppColors.primary,
                ),
                RadioListTile(
                  title:
                      Text('Parcelado', style: TextStyle(color: Colors.white)),
                  value: 'parcelado',
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finalize() async {
    final saleProvider = context.read<SaleProvider>();
    int parcelasCount = 1;

    if (saleProvider.paymentType == 'fiado' ||
        saleProvider.paymentType == 'parcelado') {
      final selectedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now().add(const Duration(days: 30)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
        helpText: 'Selecione a Data do 1º Vencimento',
      );

      if (selectedDate == null || !mounted) return;

      if (saleProvider.paymentType == 'parcelado') {
        final result = await showDialog<int>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            int count = 1;
            return AlertDialog(
              title: const Text('Número de Parcelas'),
              content: TextField(
                keyboardType: TextInputType.number,
                onChanged: (value) => count = int.tryParse(value) ?? 1,
                decoration: const InputDecoration(hintText: 'Ex: 3'),
                style:
                    const TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: const Text('Cancelar',
                      style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, count),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary),
                  child:
                      const Text('OK', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );

        if (result == null || result <= 0 || !mounted) return;

        parcelasCount = result;
      }

      List<ParcelaModel> parcelas = [];
      final installmentsCents =
          saleProvider.totalCents.splitInstallments(parcelasCount);

      for (int i = 1; i <= parcelasCount; i++) {
        DateTime dataVenc = DateTime(
            selectedDate.year, selectedDate.month + (i - 1), selectedDate.day);

        parcelas.add(ParcelaModel(
          vendaId: '',
          numeroParcela: i,
          valor: installmentsCents[i - 1].toDouble(),
          dataVencimento: dataVenc,
          status: 'pendente',
        ));
      }

      await _executeSale(saleProvider, parcelas);
    } else {
      await _executeSale(saleProvider, null);
    }
  }

  Future<void> _executeSale(
    SaleProvider provider,
    List<ParcelaModel>? parcelas,
  ) async {
    final customer = provider.selectedCustomer;
    final cartItems = List<ItemVendaModel>.from(provider.cart);
    final totalVenda = provider.total;
    final tipoPagamento = provider.paymentType;
    final telefoneCliente = customer?.celular ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await provider.finalizeSale(parcelas);

      String mensagem = 'Olá, *${customer?.nome ?? 'Cliente'}*! 👋\n\n';
      mensagem += '✅ *Sua compra foi registrada com sucesso!*\n\n';
      mensagem += '🛒 *Resumo da Compra:*\n';

      for (var item in cartItems) {
        mensagem +=
            '▪ ${item.quantidade}x ${item.produtoNome} - ${AppFormatters.formatCurrency(item.precoUnitario)}\n';
      }

      mensagem += '\n💰 *Total:* ${AppFormatters.formatCurrency(totalVenda)}\n';

      String formaPagamentoStr = '';
      String vencimentoStr = '';

      if (tipoPagamento == 'a_vista') {
        formaPagamentoStr = 'À Vista';
      } else if (tipoPagamento == 'fiado') {
        formaPagamentoStr = 'A prazo';
        if (parcelas != null && parcelas.isNotEmpty) {
          vencimentoStr =
              '🗓️ *Vencimento:* ${AppFormatters.formatDate(parcelas.first.dataVencimento)}\n';
        }
      } else if (tipoPagamento == 'parcelado') {
        if (parcelas != null && parcelas.isNotEmpty) {
          formaPagamentoStr =
              'Parcelado (${parcelas.length}x de ${AppFormatters.formatCurrency(parcelas.first.valor)})';
          vencimentoStr =
              '🗓️ *1º Vencimento:* ${AppFormatters.formatDate(parcelas.first.dataVencimento)}\n';
        } else {
          formaPagamentoStr = 'Parcelado';
        }
      }

      mensagem += '💳 *Pagamento:* $formaPagamentoStr\n';
      if (vencimentoStr.isNotEmpty) {
        mensagem += vencimentoStr;
      }

      mensagem += '\nAgradecemos a preferência! Volte sempre. 🤝';

      if (mounted) {
        Navigator.pop(context);
        setState(() => _currentStep = 0);

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Venda salva no sistema!'),
          backgroundColor: Colors.green,
        ));

        showDialog(
            context: context,
            builder: (ctx) {
              final phoneController = TextEditingController();
              final bool temTelefone = telefoneCliente.isNotEmpty;

              return AlertDialog(
                title: const Text('Venda Finalizada! 🎉'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (temTelefone) ...[
                      Text(
                          'Deseja enviar o recibo para o WhatsApp de ${customer?.nome}?'),
                      const SizedBox(height: 8),
                      Text(telefoneCliente,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green)),
                    ] else ...[
                      const Text(
                          'Este cliente não possui celular cadastrado.\nDeseja informar um número agora?'),
                      const SizedBox(height: 16),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp do Cliente',
                          hintText: 'Ex: 21999999999',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone),
                        ),
                        style: const TextStyle(color: Colors.black),
                      ),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Não Enviar',
                        style: TextStyle(color: Colors.grey)),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);

                      String numeroParaEnviar =
                          temTelefone ? telefoneCliente : phoneController.text;

                      if (numeroParaEnviar.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Nenhum número informado.'),
                                backgroundColor: Colors.orange));
                        return;
                      }

                      try {
                        await WhatsAppHelper.sendMessage(
                            numeroParaEnviar, mensagem);
                        if (!mounted) return;
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content:
                              Text('Não foi possível abrir o WhatsApp: $e'),
                          backgroundColor: Colors.red,
                        ));
                      }
                    },
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Enviar Recibo',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            });
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erro ao salvar venda: $e'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }
}
