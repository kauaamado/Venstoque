import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/produto_model.dart';
import '../../providers/stock_provider.dart';
import '../../utils/constants.dart';
import '../../utils/product_display_formatter.dart';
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
  late final TextEditingController _modelController;
  late final TextEditingController _colorController;
  late final TextEditingController _costController;
  late final TextEditingController _salePriceController;
  final Map<String, TextEditingController> _attributeControllers = {};

  String? _selectedCategory;
  String? _selectedSupplier;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.nome ?? '');
    _modelController = TextEditingController(text: product?.modelo ?? '');
    _colorController = TextEditingController(text: product?.cor ?? '');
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

    if (product != null) {
      product.atributos.forEach((key, value) {
        _attributeControllers[key] = TextEditingController(text: value);
      });
    }
    _ensureAttributeControllersFor(_selectedCategory);
  }

  void _ensureAttributeControllersFor(String? category) {
    final fields = ProductDisplayFormatter.attributeFieldsForCategory(category);
    for (final field in fields) {
      _attributeControllers.putIfAbsent(
        field.key,
        () => TextEditingController(),
      );
    }
  }

  Map<String, String> _collectAttributes() {
    final fields =
        ProductDisplayFormatter.attributeFieldsForCategory(_selectedCategory);
    final allowedKeys = fields.map((f) => f.key).toSet();
    final map = <String, String>{};
    _attributeControllers.forEach((key, controller) {
      if (allowedKeys.isNotEmpty && !allowedKeys.contains(key)) return;
      final val = controller.text.trim();
      if (val.isNotEmpty) {
        map[key] = val;
      }
    });
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final attrFields =
        ProductDisplayFormatter.attributeFieldsForCategory(_selectedCategory);
    final previewAttributes = _collectAttributes();
    final previewName = ProductDisplayFormatter.formatFields(
      nome: _nameController.text,
      categoria: _selectedCategory,
      cor: _colorController.text,
      modelo: _modelController.text,
      atributos: previewAttributes,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Produto' : 'Cadastrar Produto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CategoryDropdown(
                    value: _selectedCategory,
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value;
                        _ensureAttributeControllersFor(value);
                      });
                    },
                    validator: _requiredValue,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nome base do produto (ex.: Copo Térmico)',
                      helperText:
                          'Evite repetir cor, capacidade ou marca aqui — use os campos abaixo.',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: _requiredValue,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _modelController,
                          decoration: const InputDecoration(
                            labelText: 'Modelo (opcional)',
                            hintText: 'Ex.: Stanley, S11 Pro',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _colorController,
                          decoration: const InputDecoration(
                            labelText: 'Cor (opcional)',
                            hintText: 'Ex.: Preto, Azul',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  if (attrFields.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Detalhes da categoria (${_selectedCategory ?? ''})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final field in attrFields) ...[
                      TextFormField(
                        controller: _attributeControllers[field.key],
                        decoration: InputDecoration(
                          labelText: field.label,
                          hintText: field.hint,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                  if (previewName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Exibição automática no App e Painel',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            previewName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'No banco: nome="${_nameController.text.trim()}"'
                            '${_modelController.text.trim().isNotEmpty ? ' • modelo="${_modelController.text.trim()}"' : ''}'
                            '${_colorController.text.trim().isNotEmpty ? ' • cor="${_colorController.text.trim()}"' : ''}'
                            '${previewAttributes.isNotEmpty ? ' • atributos=$previewAttributes' : ''}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _costController,
                          decoration: const InputDecoration(
                            labelText: 'Custo Unitário (R\$)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _requiredValue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _salePriceController,
                          decoration: const InputDecoration(
                            labelText: 'Preço de Venda (R\$)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _requiredValue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SupplierDropdown(
                    value: _selectedSupplier,
                    onChanged: (value) {
                      setState(() => _selectedSupplier = value);
                    },
                    validator: _requiredValue,
                  ),
                  const SizedBox(height: 28),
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
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;

    final costPrice = _parseCurrency(_costController.text);
    final salePrice = _parseCurrency(_salePriceController.text);
    if (costPrice < 0 || salePrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe custo válido (≥ 0) e preço de venda maior que zero.',
          ),
        ),
      );
      return;
    }

    final current = widget.product;
    final product = ProdutoModel(
      localId: current?.localId,
      id: current?.id,
      nome: _nameController.text.trim(),
      categoria: _selectedCategory ?? '',
      fornecedor: _selectedSupplier ?? '',
      cor: _colorController.text.trim().isEmpty
          ? null
          : _colorController.text.trim(),
      modelo: _modelController.text.trim().isEmpty
          ? null
          : _modelController.text.trim(),
      atributos: _collectAttributes(),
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
    return double.tryParse(normalized) ?? -1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _costController.dispose();
    _salePriceController.dispose();
    for (final c in _attributeControllers.values) {
      c.dispose();
    }
    super.dispose();
  }
}
