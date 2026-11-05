import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';

import '../models/catalogo_tipo.dart';
import '../models/local/catalogo_model.dart';
import '../models/local/produto_model.dart';
import '../models/local/sync_state_model.dart';
import '../services/sync_mutation_queue.dart';

/// Catálogo de nomes da empresa (fornecedores ou categorias), persistido no
/// Isar e sincronizado pela outbox.
abstract class CatalogProvider with ChangeNotifier {
  CatalogProvider(this._isar, this.tipo, {required String empresaId})
      : _empresaId = empresaId.trim() {
    if (_empresaId.isEmpty) {
      throw ArgumentError.value(
        empresaId,
        'empresaId',
        'O identificador da empresa não pode ser vazio.',
      );
    }

    _subscription =
        _isar.catalogoLocals.watchLazy(fireImmediately: true).listen(
              (_) => unawaited(load()),
              onError: _handleWatcherError,
            );
  }

  final Isar _isar;
  final CatalogoTipo tipo;
  final String _empresaId;
  late final StreamSubscription<void> _subscription;

  List<String> _names = [];
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;

  List<String> get names => List.unmodifiable(_names);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _setLoading(true);
    try {
      await _refresh();
      _errorMessage = null;
    } catch (error, stackTrace) {
      _recordError('Erro ao carregar o catálogo local', error, stackTrace);
    } finally {
      _setLoading(false);
    }
  }

  /// Quantos produtos usam o [name] neste catálogo.
  Future<int> usageCount(String name) async {
    final key = _keyOf(name);
    final products = await _isar.produtoLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .findAll();
    return products
        .where((product) => _keyOf(_productValue(product)) == key)
        .length;
  }

  /// Quantos produtos usam cada nome do catálogo, indexado pelo nome.
  Future<Map<String, int>> usageCounts() async {
    final products = await _isar.produtoLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .findAll();
    final byKey = <String, int>{};
    for (final product in products) {
      final key = _keyOf(_productValue(product));
      if (key.isEmpty) continue;
      byKey[key] = (byKey[key] ?? 0) + 1;
    }
    return {for (final name in _names) name: byKey[_keyOf(name)] ?? 0};
  }

  /// Cadastra o item e devolve o nome canônico. Se já existir um nome
  /// equivalente (sem distinção de caixa), devolve o existente.
  Future<String> add(String name) async {
    final trimmed = _requiredName(name);
    final key = _keyOf(trimmed);

    final canonical = await _isar.writeTxn(() async {
      final existing = await _findActive(key);
      if (existing != null) return existing.nome;

      final local = CatalogoLocal()
        ..tipo = tipo.entity
        ..empresaId = _empresaId
        ..nome = trimmed
        ..nomeChave = key;
      await _isar.catalogoLocals.put(local);
      await SyncMutationQueue.queueCatalogo(
        isar: _isar,
        tenantId: _empresaId,
        tipo: tipo,
        item: local,
      );
      return trimmed;
    });
    await _refreshAfterWrite();
    return canonical;
  }

  /// Renomeia o item e propaga o novo nome ao texto dos produtos locais que
  /// o usam (o servidor faz o mesmo para os demais aparelhos).
  Future<void> rename(String oldName, String newName) async {
    final trimmed = _requiredName(newName);
    final oldKey = _keyOf(oldName);
    final newKey = _keyOf(trimmed);

    await _isar.writeTxn(() async {
      final current = await _findActive(oldKey);
      if (current == null) {
        throw StateError('Item não encontrado.');
      }
      final clash = await _findActive(newKey);
      if (clash != null && clash.id != current.id) {
        throw ArgumentError.value(
          newName,
          'newName',
          'Já existe um item com este nome.',
        );
      }

      current
        ..nome = trimmed
        ..nomeChave = newKey
        ..syncPending = current.supabaseId != null;
      await _isar.catalogoLocals.put(current);
      await SyncMutationQueue.queueCatalogo(
        isar: _isar,
        tenantId: _empresaId,
        tipo: tipo,
        item: current,
      );
      await _propagateRenameToProducts(oldKey, trimmed);
    });
    await _refreshAfterWrite();
  }

  /// Remove o item do catálogo. Os produtos que o usam não mudam.
  Future<void> remove(String name) async {
    await _isar.writeTxn(() async {
      final current = await _findActive(_keyOf(name));
      if (current == null) return;

      if (current.supabaseId == null) {
        // Nunca chegou ao servidor: descarta o registro e a fila dele.
        await _isar.syncMutationLocals
            .filter()
            .tenantIdEqualTo(_empresaId)
            .entityEqualTo(tipo.entity)
            .localIdEqualTo(current.id)
            .stateEqualTo('queued')
            .deleteAll();
        await _isar.catalogoLocals.delete(current.id);
        return;
      }

      current
        ..pendingDelete = true
        ..syncPending = true;
      await _isar.catalogoLocals.put(current);
      await SyncMutationQueue.queueCatalogo(
        isar: _isar,
        tenantId: _empresaId,
        tipo: tipo,
        item: current,
      );
    });
    await _refreshAfterWrite();
  }

  String _productValue(ProdutoLocal product) =>
      tipo == CatalogoTipo.fornecedores
          ? product.fornecedor
          : product.categoria;

  void _setProductValue(ProdutoLocal product, String value) {
    if (tipo == CatalogoTipo.fornecedores) {
      product.fornecedor = value;
    } else {
      product.categoria = value;
    }
  }

  String get _payloadKey =>
      tipo == CatalogoTipo.fornecedores ? 'fornecedor' : 'categoria';

  Future<void> _propagateRenameToProducts(String oldKey, String newName) async {
    final products = await _isar.produtoLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .findAll();
    final changed = <ProdutoLocal>[];
    for (final product in products) {
      if (_keyOf(_productValue(product)) != oldKey) continue;
      _setProductValue(product, newName);
      changed.add(product);
    }
    if (changed.isNotEmpty) await _isar.produtoLocals.putAll(changed);

    // Mutations de produto ainda na fila carregam o texto antigo no payload.
    final queued = await _isar.syncMutationLocals
        .filter()
        .tenantIdEqualTo(_empresaId)
        .entityEqualTo('produtos')
        .stateEqualTo('queued')
        .findAll();
    for (final mutation in queued) {
      final payload = jsonDecode(mutation.payloadJson);
      if (payload is! Map<String, dynamic>) continue;
      final value = payload[_payloadKey];
      if (value is! String || _keyOf(value) != oldKey) continue;
      payload[_payloadKey] = newName;
      mutation.payloadJson = jsonEncode(payload);
      await _isar.syncMutationLocals.put(mutation);
    }
  }

  Future<CatalogoLocal?> _findActive(String key) {
    return _isar.catalogoLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .tipoEqualTo(tipo.entity)
        .nomeChaveEqualTo(key)
        .pendingDeleteEqualTo(false)
        .findFirst();
  }

  Future<void> _refresh() async {
    final items = await _isar.catalogoLocals
        .filter()
        .empresaIdEqualTo(_empresaId)
        .tipoEqualTo(tipo.entity)
        .pendingDeleteEqualTo(false)
        .findAll();
    // Nomes equivalentes (duplicata transitória do sync) aparecem uma vez só,
    // preferindo o registro já sincronizado.
    items.sort((a, b) =>
        (a.supabaseId == null ? 1 : 0).compareTo(b.supabaseId == null ? 1 : 0));
    final byKey = <String, String>{};
    for (final item in items) {
      byKey.putIfAbsent(item.nomeChave, () => item.nome);
    }
    final names = byKey.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    _names = names;
    _notifyListeners();
  }

  Future<void> _refreshAfterWrite() async {
    try {
      await _refresh();
    } catch (error, stackTrace) {
      _recordError('Erro ao atualizar o catálogo local', error, stackTrace);
    }
  }

  String _requiredName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Informe o nome.');
    }
    return trimmed;
  }

  String _keyOf(String name) => name.trim().toLowerCase();

  void _setLoading(bool value) {
    if (_isDisposed || _isLoading == value) return;
    _isLoading = value;
    _notifyListeners();
  }

  void _recordError(String message, Object error, StackTrace stackTrace) {
    if (_isDisposed) return;
    _errorMessage = message;
    debugPrint('$message: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  void _handleWatcherError(Object error, StackTrace stackTrace) {
    _recordError('Erro ao observar o catálogo local', error, stackTrace);
    _notifyListeners();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
