import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:uuid/uuid.dart';

import '../models/local/cliente_model.dart';
import '../models/catalogo_tipo.dart';
import '../models/local/catalogo_model.dart';
import '../models/local/produto_model.dart';
import '../models/local/sync_state_model.dart';

class SyncMutationQueue {
  const SyncMutationQueue._();

  static Future<void> queueCliente(
    Isar isar,
    String tenantId,
    ClienteLocal cliente, {
    String? operation,
  }) async {
    await _queue(
      isar: isar,
      tenantId: tenantId,
      entity: 'clientes',
      localId: cliente.id,
      remoteId: cliente.supabaseId,
      operation: operation ??
          (cliente.supabaseId == null
              ? 'insert'
              : (cliente.pendingDelete ? 'delete' : 'update')),
      baseRowVersion: cliente.rowVersion == 0 ? null : cliente.rowVersion,
      payload: <String, dynamic>{
        'nome': cliente.nome,
        'celular': cliente.celular,
        'referencia': cliente.referencia,
        'observacoes': cliente.observacoes,
        'ativo': cliente.ativo,
        'legacy_id': cliente.legacyId,
      },
    );
  }

  static Future<void> queueProduto(
    Isar isar,
    String tenantId,
    ProdutoLocal produto, {
    bool includeStock = true,
    String? operation,
  }) async {
    Map<String, dynamic> atributosMap = const {};
    final rawAtributos = produto.atributosJson;
    if (rawAtributos != null && rawAtributos.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawAtributos);
        if (decoded is Map) {
          atributosMap = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final payload = <String, dynamic>{
      'nome': produto.nome,
      'categoria': produto.categoria,
      'fornecedor': produto.fornecedor,
      'cor': produto.cor,
      'modelo': produto.modelo,
      'atributos': atributosMap,
      'sku': produto.sku,
      'codigo_barras': produto.codigoBarras,
      'produto_pai_id': produto.produtoPaiId,
      'slug': produto.slug,
      'preco_custo': produto.precoCusto,
      'valor_venda': produto.valorVenda,
      'preco_avista': produto.precoAvista,
      'preco_promocional': produto.precoPromocional,
      'promocao_ate': produto.promocaoAte?.toIso8601String(),
      'estoque_minimo': produto.estoqueMinimo,
      'estoque_reservado': produto.estoqueReservado,
      'estoque_encomendado': produto.estoqueEncomendado,
      'previsao_entrega_em': produto.previsaoEntregaEm == null
          ? null
          : '${produto.previsaoEntregaEm!.year.toString().padLeft(4, '0')}-'
              '${produto.previsaoEntregaEm!.month.toString().padLeft(2, '0')}-'
              '${produto.previsaoEntregaEm!.day.toString().padLeft(2, '0')}',
      'ativo': produto.ativo,
      'imagem_url': produto.imagemUrl,
      'fotos': List<String>.from(produto.fotos),
      'descricao': produto.descricao,
      'anunciado_fb': produto.anunciadoFb,
      'anunciado_olx': produto.anunciadoOlx,
      'anunciado_fb_em': produto.anunciadoFbEm?.toIso8601String(),
      'anunciado_olx_em': produto.anunciadoOlxEm?.toIso8601String(),
      'excluido_em': produto.excluidoEm?.toIso8601String(),
    };
    if (includeStock) payload['quantidade_estoque'] = produto.quantidadeEstoque;
    await _queue(
      isar: isar,
      tenantId: tenantId,
      entity: 'produtos',
      localId: produto.id,
      remoteId: produto.supabaseId,
      operation: operation ??
          (produto.supabaseId == null
              ? 'insert'
              : (produto.pendingDelete ? 'delete' : 'update')),
      baseRowVersion: produto.rowVersion == 0 ? null : produto.rowVersion,
      payload: payload,
    );
  }

  static Future<void> queueCatalogo({
    required Isar isar,
    required String tenantId,
    required CatalogoTipo tipo,
    required CatalogoLocal item,
    String? operation,
  }) async {
    final resolvedOperation = operation ??
        (item.supabaseId == null
            ? 'insert'
            : (item.pendingDelete ? 'delete' : 'update'));
    final payload = <String, dynamic>{'nome': item.nome};

    // Um update ainda na fila absorve o seguinte (update ou delete): enviar
    // dois comandos com a mesma versão base geraria conflito no servidor.
    if (resolvedOperation == 'update' || resolvedOperation == 'delete') {
      final pendingUpdate = await isar.syncMutationLocals
          .filter()
          .tenantIdEqualTo(tenantId)
          .entityEqualTo(tipo.entity)
          .localIdEqualTo(item.id)
          .stateEqualTo('queued')
          .operationEqualTo('update')
          .findFirst();
      if (pendingUpdate != null) {
        pendingUpdate
          ..operation = resolvedOperation
          ..payloadJson = jsonEncode(payload);
        await isar.syncMutationLocals.put(pendingUpdate);
        return;
      }
    }

    await _queue(
      isar: isar,
      tenantId: tenantId,
      entity: tipo.entity,
      localId: item.id,
      remoteId: item.supabaseId,
      operation: resolvedOperation,
      baseRowVersion: item.rowVersion == 0 ? null : item.rowVersion,
      payload: payload,
    );
  }

  static Future<void> queueEstoqueDelta({
    required Isar isar,
    required String tenantId,
    required ProdutoLocal produto,
    required int delta,
    String tipo = 'entrada_compra',
    double? custoUnitarioEntrada,
    String? motivo,
  }) async {
    if (delta == 0 || produto.supabaseId == null) return;
    final operationId = const Uuid().v4();
    final mutation = SyncMutationLocal()
      ..tenantId = tenantId
      ..operationId = operationId
      ..entity = 'estoque'
      ..operation = 'delta'
      ..localId = produto.id
      ..remoteId = produto.supabaseId
      ..payloadJson = jsonEncode(<String, dynamic>{
        'produto_id': produto.supabaseId,
        'quantidade_delta': delta,
        'tipo': tipo,
        if (custoUnitarioEntrada != null)
          'custo_unitario_entrada': custoUnitarioEntrada,
        if (motivo != null && motivo.trim().isNotEmpty) 'motivo': motivo.trim(),
      });
    await isar.syncMutationLocals.put(mutation);
  }

  static Future<void> queueSaleExchange({
    required Isar isar,
    required String tenantId,
    required String operationId,
    required int saleLocalId,
    required String? saleRemoteId,
    required List<Map<String, dynamic>> returnedItems,
    required List<Map<String, dynamic>> newItems,
    required String tipoAcerto,
    String? formaPagamentoAcerto,
    required String motivo,
  }) async {
    final mutation = SyncMutationLocal()
      ..tenantId = tenantId
      ..operationId = operationId
      ..entity = 'troca_venda'
      ..operation = 'exchange'
      ..localId = saleLocalId
      ..remoteId = saleRemoteId
      ..payloadJson = jsonEncode(<String, dynamic>{
        'returned_items': returnedItems,
        'new_items': newItems,
        'tipo_acerto': tipoAcerto,
        if (formaPagamentoAcerto != null &&
            formaPagamentoAcerto.trim().isNotEmpty)
          'forma_pagamento_acerto': formaPagamentoAcerto.trim(),
        'motivo': motivo.trim(),
      });
    await isar.syncMutationLocals.put(mutation);
  }

  static Future<void> queueSaleMetadataEdit({
    required Isar isar,
    required String tenantId,
    required String operationId,
    required int saleLocalId,
    required String? saleRemoteId,
    int? clienteLocalId,
    String? clienteRemoteId,
    String? tipoPagamento,
    String? observacoes,
    required String motivo,
  }) async {
    final mutation = SyncMutationLocal()
      ..tenantId = tenantId
      ..operationId = operationId
      ..entity = 'venda_metadata'
      ..operation = 'edit_metadata'
      ..localId = saleLocalId
      ..remoteId = saleRemoteId
      ..payloadJson = jsonEncode(<String, dynamic>{
        if (clienteLocalId != null) 'cliente_local_id': clienteLocalId,
        if (clienteRemoteId != null) 'cliente_id': clienteRemoteId,
        if (tipoPagamento != null) 'tipo_pagamento': tipoPagamento,
        if (observacoes != null) 'observacoes': observacoes,
        'motivo': motivo.trim(),
      });
    await isar.syncMutationLocals.put(mutation);
  }

  static Future<void> queueSaleCancel({
    required Isar isar,
    required String tenantId,
    required String operationId,
    required int saleLocalId,
    required String? saleRemoteId,
    required String motivo,
  }) async {
    final mutation = SyncMutationLocal()
      ..tenantId = tenantId
      ..operationId = operationId
      ..entity = 'venda_cancel'
      ..operation = 'cancel'
      ..localId = saleLocalId
      ..remoteId = saleRemoteId
      ..payloadJson = jsonEncode(<String, dynamic>{
        'motivo': motivo.trim(),
      });
    await isar.syncMutationLocals.put(mutation);
  }

  static Future<void> _queue({
    required Isar isar,
    required String tenantId,
    required String entity,
    required int localId,
    required String? remoteId,
    required String operation,
    required int? baseRowVersion,
    required Map<String, dynamic> payload,
  }) async {
    final existing = await isar.syncMutationLocals
        .filter()
        .tenantIdEqualTo(tenantId)
        .entityEqualTo(entity)
        .localIdEqualTo(localId)
        .stateEqualTo('queued')
        .findFirst();
    if (existing != null && existing.operation == 'insert') {
      existing
        ..remoteId = remoteId
        ..payloadJson = jsonEncode(payload)
        ..baseRowVersion = baseRowVersion;
      await isar.syncMutationLocals.put(existing);
      return;
    }

    final mutation = SyncMutationLocal()
      ..tenantId = tenantId
      ..operationId = const Uuid().v4()
      ..entity = entity
      ..operation = operation
      ..localId = localId
      ..remoteId = remoteId
      ..baseRowVersion = baseRowVersion
      ..payloadJson = jsonEncode(payload);
    await isar.syncMutationLocals.put(mutation);
  }
}
