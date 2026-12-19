import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/produto_model.dart';
import '../../providers/stock_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/category_dropdown.dart';
import '../../widgets/supplier_dropdown.dart';

class RegisterProductScreen extends StatefulWidget {
  const RegisterProductScreen({super.key, this.product});

  final ProdutoModel? product;

  @override
  State<RegisterProductScreen> createState() => _RegisterProductScreenState();
}

class _RegisterProductScreenState extends State<RegisterProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _costController;
  late final TextEditingController _salePriceController;

  String? _selectedCategory;
  String? _selectedSupplier;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.nome ?? '');
    _costController = TextEditingController(
      text: product == null
          ? ''
          : product.precoCusto.toStringAsFixed(2).replaceAll('.', ','),
    );
    _salePriceController = TextEditingController(
      text: product == null
          ? ''
          : product.valorVenda.toStringAsFixed(2).replaceAll('.', ','),
    );
    _selectedCategory = product?.categoria;
    _selectedSupplier = product?.fornecedor;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Produto' : 'Cadastrar Produto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              CategoryDropdown(
                value: _selectedCategory,
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
                validator: _requiredValue,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome do Produto'),
                validator: _requiredValue,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _costController,
                decoration: const InputDecoration(
                  labelText: 'Custo Unitário (R\$)',
                ),
                keyboardType: TextInputType.number,
                validator: _requiredValue,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _salePriceController,
                decoration: const InputDecoration(
                  labelText: 'Preço de Venda (R\$)',
                ),
                keyboardType: TextInputType.number,
                validator: _requiredValue,
              ),
              const SizedBox(height: 24),
              SupplierDropdown(
                value: _selectedSupplier,
                onChanged: (value) {
                  setState(() => _selectedSupplier = value);
                },
                validator: _requiredValue,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _isEditing ? 'SALVAR ALTERAÇÕES' : 'SALVAR PRODUTO',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;

    final costPrice = _parseCurrency(_costController.text);
    final salePrice = _parseCurrency(_salePriceController.text);
    if (costPrice <= 0 || salePrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe valores de custo e venda maiores que zero.'),
        ),
      );
      return;
    }

    final current = widget.product;
    final product = ProdutoModel(
      localId: current?.localId,
      id: current?.id,
      nome: _nameController.text,
      categoria: _selectedCategory ?? '',
      fornecedor: _selectedSupplier ?? '',
      cor: current?.cor,
      modelo: current?.modelo,
      sku: current?.sku,
      codigoBarras: current?.codigoBarras,
      produtoPaiId: current?.produtoPaiId,
      slug: current?.slug,
      precoCusto: costPrice,
      valorVenda: salePrice,
      precoAvista: current?.precoAvista,
      precoPromocional: current?.precoPromocional,
      promocaoAte: current?.promocaoAte,
      quantidadeEstoque: current?.quantidadeEstoque ?? 0,
      estoqueMinimo: current?.estoqueMinimo ?? 0,
      estoqueReservado: current?.estoqueReservado ?? 0,
      estoqueEncomendado: current?.estoqueEncomendado ?? 0,
      previsaoEntregaEm: current?.previsaoEntregaEm,
      ativo: current?.ativo ?? true,
      imagemUrl: current?.imagemUrl,
      fotos: current?.fotos ?? const [],
      descricao: current?.descricao,
      anunciadoFb: current?.anunciadoFb ?? false,
      anunciadoOlx: current?.anunciadoOlx ?? false,
      anunciadoFbEm: current?.anunciadoFbEm,
      anunciadoOlxEm: current?.anunciadoOlxEm,
      excluidoEm: current?.excluidoEm,
    );

    try {
      final provider = context.read<StockProvider>();
      if (_isEditing) {
        await provider.updateProduct(product);
      } else {
        await provider.addProduct(product);
      }
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Produto atualizado com sucesso!'
                : 'Produto cadastrado com sucesso!',
          ),
        ),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar produto: $error')),
      );
    }
  }

  String? _requiredValue(String? value) {
    return value == null || value.trim().isEmpty ? 'Obrigatório' : null;
  }

  double _parseCurrency(String text) {
    final trimmed = text.trim();
    final normalized = trimmed.contains(',')
        ? trimmed.replaceAll('.', '').replaceAll(',', '.')
        : trimmed;
    return double.tryParse(normalized) ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    _salePriceController.dispose();
    super.dispose();
  }
}
