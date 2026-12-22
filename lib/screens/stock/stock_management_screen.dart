import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/produto_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/stock_provider.dart';
import '../../providers/supplier_provider.dart';
import '../../providers/sync_controller.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/product_display_formatter.dart';
import '../../utils/search_helper.dart';
import '../../utils/sync_feedback.dart';
import '../../widgets/custom_search_bar.dart';
import '../../widgets/sync_status_button.dart';
import '../catalog/catalog_management_screen.dart';
import 'register_entry_screen.dart';
import 'register_product_screen.dart';

enum _ProductAction { edit, delete }

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  String? _selectedFilter;
  String? _selectedCategory;
  String? _selectedColor;
  String? _selectedBrand;
  bool _onlyInStock = false;
  String _searchQuery = '';

  List<ProdutoModel>? _cachedFacetsSource;
  List<String> _cachedSortedCategories = const [];
  List<String> _cachedSortedColors = const [];
  List<String> _cachedSortedBrands = const [];

  List<ProdutoModel>? _cachedProductsSource;
  String _cachedQuery = '';
  String? _cachedCategory;
  String? _cachedColor;
  String? _cachedBrand;
  bool _cachedOnlyInStock = false;
  String? _cachedFilter;
  List<ProdutoModel> _cachedProcessed = const [];

  static const _filterOptions = [
    'Nome (A–Z)',
    'Preço de Custo (Crescente)',
    'Preço de Custo (Decrescente)',
    'Preço de Venda (Crescente)',
    'Preço de Venda (Decrescente)',
    'Quantidade (Crescente)',
    'Quantidade (Decrescente)',
  ];

  bool get _hasActiveCriteria =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != null ||
      _selectedColor != null ||
      _selectedBrand != null ||
      _onlyInStock ||
      _selectedFilter != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockProvider>().loadProducts();
    });
  }

  Future<void> _refreshProducts() async {
    final report = await context.read<SyncController>().refreshProducts();
    if (!mounted) return;
    await context.read<StockProvider>().loadProducts();
    if (!mounted) return;
    showSyncFeedback(context, report);
  }

  void _openCatalog(String catalog) {
    final screen = catalog == 'fornecedores'
        ? CatalogManagementScreen<SupplierProvider>(
            labels: CatalogLabels.fornecedores,
          )
        : CatalogManagementScreen<CategoryProvider>(
            labels: CatalogLabels.categorias,
          );
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _ensureFacets(List<ProdutoModel> products) {
    if (identical(_cachedFacetsSource, products)) return;
    final categories = <String>{};
    final colors = <String>{};
    final brands = <String>{};

    for (final product in products) {
      if (product.categoria.isNotEmpty) categories.add(product.categoria);
      final cor = product.cor?.trim() ?? '';
      if (cor.isNotEmpty) colors.add(cor);
      final brand = (product.atributos['marca'] ?? product.modelo ?? '').trim();
      if (brand.isNotEmpty) brands.add(brand);
    }

    _cachedFacetsSource = products;
    _cachedSortedCategories = categories.toList()..sort();
    _cachedSortedColors = colors.toList()..sort();
    _cachedSortedBrands = brands.toList()..sort();
  }

  List<ProdutoModel> _computeProducts(List<ProdutoModel> products) {
    if (!_hasActiveCriteria) return const [];
    if (identical(_cachedProductsSource, products) &&
        _cachedQuery == _searchQuery &&
        _cachedCategory == _selectedCategory &&
        _cachedColor == _selectedColor &&
        _cachedBrand == _selectedBrand &&
        _cachedOnlyInStock == _onlyInStock &&
        _cachedFilter == _selectedFilter) {
      return _cachedProcessed;
    }

    final searchedProducts = SearchHelper.filterList(
      items: products,
      query: _searchQuery,
      searchBy: (product) =>
          '${ProductDisplayFormatter.format(product)} ${product.nome} '
          '${product.categoria} ${product.fornecedor} '
          '${product.cor ?? ''} ${product.modelo ?? ''} '
          '${product.atributos.values.join(' ')}',
    );
    final filteredProducts = searchedProducts.where((product) {
      if (_selectedCategory != null &&
          _selectedCategory != 'Todas' &&
          product.categoria != _selectedCategory) {
        return false;
      }
      if (_selectedColor != null &&
          (product.cor?.trim() ?? '') != _selectedColor) {
        return false;
      }
      if (_selectedBrand != null) {
        final brand =
            (product.atributos['marca'] ?? product.modelo ?? '').trim();
        if (brand != _selectedBrand) return false;
      }
      if (_onlyInStock && product.quantidadeEstoque <= 0) {
        return false;
      }
      return true;
    });
    final processed = _sortProducts(filteredProducts);

    _cachedProductsSource = products;
    _cachedQuery = _searchQuery;
    _cachedCategory = _selectedCategory;
    _cachedColor = _selectedColor;
    _cachedBrand = _selectedBrand;
    _cachedOnlyInStock = _onlyInStock;
    _cachedFilter = _selectedFilter;
    _cachedProcessed = processed;
    return processed;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();
    final products = provider.products;
    _ensureFacets(products);
    final sortedCategories = _cachedSortedCategories;
    final sortedColors = _cachedSortedColors;
    final sortedBrands = _cachedSortedBrands;
    final processedProducts = _computeProducts(products);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciar Estoque'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Cadastros',
            onSelected: _openCatalog,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'fornecedores', child: Text('Fornecedores')),
              PopupMenuItem(value: 'categorias', child: Text('Categorias')),
            ],
          ),
          const SyncStatusButton(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshProducts,
        child: provider.isLoading && products.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 400,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomSearchBar(
                              hintText: 'Buscar produto...',
                              debounceDuration:
                                  const Duration(milliseconds: 220),
                              onChanged: (value) {
                                setState(() => _searchQuery = value);
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Filtrar Produtos',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (_selectedCategory != null ||
                                    _selectedColor != null ||
                                    _selectedBrand != null ||
                                    _onlyInStock ||
                                    _selectedFilter != null)
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedCategory = null;
                                        _selectedColor = null;
                                        _selectedBrand = null;
                                        _onlyInStock = false;
                                        _selectedFilter = null;
                                      });
                                    },
                                    child: const Text('Limpar'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey('cat_$_selectedCategory'),
                                    initialValue:
                                        _selectedCategory == 'Todas' ||
                                                sortedCategories
                                                    .contains(_selectedCategory)
                                            ? _selectedCategory
                                            : null,
                                    decoration: _dropdownDecoration(),
                                    items: [
                                      const DropdownMenuItem(
                                        value: 'Todas',
                                        child: Text('Todas'),
                                      ),
                                      ...sortedCategories.map(
                                        (category) => DropdownMenuItem(
                                          value: category,
                                          child: Text(
                                            category,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      setState(() => _selectedCategory = value);
                                    },
                                    isExpanded: true,
                                    hint: const Text('Categoria'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey('flt_$_selectedFilter'),
                                    initialValue:
                                        _filterOptions.contains(_selectedFilter)
                                            ? _selectedFilter
                                            : null,
                                    decoration: _dropdownDecoration(),
                                    items: _filterOptions
                                        .map(
                                          (filter) => DropdownMenuItem(
                                            value: filter,
                                            child: Text(
                                              filter,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      setState(() => _selectedFilter = value);
                                    },
                                    isExpanded: true,
                                    hint: const Text('Ordenar por'),
                                  ),
                                ),
                              ],
                            ),
                            if (sortedColors.isNotEmpty ||
                                sortedBrands.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  if (sortedColors.isNotEmpty)
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        key: ValueKey('cor_$_selectedColor'),
                                        initialValue: sortedColors
                                                .contains(_selectedColor)
                                            ? _selectedColor
                                            : null,
                                        decoration: _dropdownDecoration(),
                                        items: sortedColors
                                            .map(
                                              (c) => DropdownMenuItem(
                                                value: c,
                                                child: Text(
                                                  c,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (value) {
                                          setState(
                                            () => _selectedColor = value,
                                          );
                                        },
                                        isExpanded: true,
                                        hint: const Text('Cor'),
                                      ),
                                    ),
                                  if (sortedColors.isNotEmpty &&
                                      sortedBrands.isNotEmpty)
                                    const SizedBox(width: 12),
                                  if (sortedBrands.isNotEmpty)
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        key: ValueKey('brd_$_selectedBrand'),
                                        initialValue: sortedBrands
                                                .contains(_selectedBrand)
                                            ? _selectedBrand
                                            : null,
                                        decoration: _dropdownDecoration(),
                                        items: sortedBrands
                                            .map(
                                              (b) => DropdownMenuItem(
                                                value: b,
                                                child: Text(
                                                  b,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (value) {
                                          setState(
                                            () => _selectedBrand = value,
                                          );
                                        },
                                        isExpanded: true,
                                        hint: const Text('Marca / Modelo'),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 6),
                            FilterChip(
                              label: const Text('Somente em estoque'),
                              selected: _onlyInStock,
                              onSelected: (selected) {
                                setState(() => _onlyInStock = selected);
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: !_hasActiveCriteria
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(24),
                                children: [
                                  const SizedBox(height: 40),
                                  const Icon(
                                    Icons.inventory_2_outlined,
                                    size: 56,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Pesquise um produto ou selecione uma categoria para listar.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (products.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      '${products.length} produtos cadastrados',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            : processedProducts.isEmpty
                                ? ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: const [
                                      SizedBox(
                                        height: 300,
                                        child: Center(
                                          child: Text(
                                            'Nenhum produto encontrado.',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      148,
                                    ),
                                    itemCount: processedProducts.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 6),
                                    itemBuilder: (context, index) {
                                      return _buildProductCard(
                                        context,
                                        processedProducts[index],
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'registerProduct',
            onPressed: () => _openProductForm(),
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add_box, color: Colors.white),
            label: const Text(
              'Novo Produto',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'registerEntry',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RegisterEntryScreen(),
                ),
              );
            },
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
            label: const Text(
              'Nova Entrada',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductThumbnail(ProdutoModel product) {
    final thumbUrl = (product.imagemUrl?.trim().isNotEmpty == true)
        ? product.imagemUrl!.trim()
        : (product.fotos.isNotEmpty ? product.fotos.first.trim() : '');

    Widget placeholder() => Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade800),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            size: 22,
            color: Colors.grey,
          ),
        );

    if (thumbUrl.isEmpty) {
      return placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        thumbUrl,
        width: 48,
        height: 48,
        cacheWidth: 96,
        cacheHeight: 96,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProdutoModel product) {
    final stockColor = product.quantidadeEstoque <= 0
        ? Colors.redAccent
        : product.isLowStock
            ? Colors.orangeAccent
            : Colors.greenAccent;
    final fornecedor = product.fornecedor.isEmpty ? '-' : product.fornecedor;

    return RepaintBoundary(
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: Colors.grey.shade800),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _openProductForm(product),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
            child: Row(
              children: [
                _buildProductThumbnail(product),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ProductDisplayFormatter.format(product),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$fornecedor • Custo: ${AppFormatters.formatCurrency(product.precoCusto)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: stockColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: stockColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    'Qtd: ${product.quantidadeEstoque}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: stockColor,
                    ),
                  ),
                ),
                PopupMenuButton<_ProductAction>(
                  padding: EdgeInsets.zero,
                  onSelected: (action) {
                    switch (action) {
                      case _ProductAction.edit:
                        _openProductForm(product);
                      case _ProductAction.delete:
                        _confirmDelete(product);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _ProductAction.edit,
                      child: Text('Editar'),
                    ),
                    PopupMenuItem(
                      value: _ProductAction.delete,
                      child: Text('Remover'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<ProdutoModel> _sortProducts(Iterable<ProdutoModel> products) {
    final sortedProducts = products.toList();
    sortedProducts.sort((first, second) {
      switch (_selectedFilter) {
        case 'Preço de Custo (Crescente)':
          return first.precoCusto.compareTo(second.precoCusto);
        case 'Preço de Custo (Decrescente)':
          return second.precoCusto.compareTo(first.precoCusto);
        case 'Preço de Venda (Crescente)':
          return first.valorVenda.compareTo(second.valorVenda);
        case 'Preço de Venda (Decrescente)':
          return second.valorVenda.compareTo(first.valorVenda);
        case 'Quantidade (Crescente)':
          return first.quantidadeEstoque.compareTo(second.quantidadeEstoque);
        case 'Quantidade (Decrescente)':
          return second.quantidadeEstoque.compareTo(first.quantidadeEstoque);
        default:
          return first.nome.toLowerCase().compareTo(
                second.nome.toLowerCase(),
              );
      }
    });
    return sortedProducts;
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 16,
      ),
    );
  }

  void _openProductForm([ProdutoModel? product]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterProductScreen(product: product),
      ),
    );
  }

  Future<void> _confirmDelete(ProdutoModel product) async {
    final localId = product.localId;
    if (localId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover produto'),
        content: Text(
          'Deseja remover ${product.nome}? Produtos presentes em vendas serão apenas desativados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final result = await context.read<StockProvider>().deleteProduct(localId);
      if (!mounted) return;
      final message = result == ProductDeleteResult.deactivated
          ? 'Produto desativado porque possui vendas.'
          : 'Produto removido.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao remover produto: $error')),
      );
    }
  }
}
