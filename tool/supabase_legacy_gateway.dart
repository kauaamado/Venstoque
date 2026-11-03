import 'package:supabase/supabase.dart';

import 'legacy_migration_core.dart';

const _pageSize = 500;

class SupabaseLegacyMigrationGateway implements LegacyMigrationGateway {
  SupabaseLegacyMigrationGateway(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> fetchClientes(String empresaId) =>
      _fetchPages(
        (from, to) => _client
            .from('clientes')
            .select()
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      );

  @override
  Future<List<Map<String, dynamic>>> fetchProdutos(String empresaId) =>
      _fetchPages(
        (from, to) => _client
            .from('produtos')
            .select()
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      );

  @override
  Future<List<Map<String, dynamic>>> fetchVendas(String empresaId) =>
      _fetchPages(
        (from, to) => _client
            .from('vendas')
            .select()
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      );

  @override
  Future<List<Map<String, dynamic>>> fetchItensVenda(String empresaId) =>
      _fetchPages(
        (from, to) => _client
            .from('itens_venda')
            .select('*, vendas!inner(empresa_id)')
            .eq('vendas.empresa_id', empresaId)
            .order('id')
            .range(from, to),
      );

  @override
  Future<List<Map<String, dynamic>>> fetchParcelas(String empresaId) =>
      _fetchPages(
        (from, to) => _client
            .from('parcelas')
            .select()
            .eq('empresa_id', empresaId)
            .order('id')
            .range(from, to),
      );

  @override
  Future<List<Map<String, dynamic>>> insertClientes(
    List<Map<String, dynamic>> payload,
  ) =>
      _insert('clientes', payload, 'id, legacy_id');

  @override
  Future<List<Map<String, dynamic>>> insertProdutos(
    List<Map<String, dynamic>> payload,
  ) =>
      _insert('produtos', payload, 'id, nome, categoria, fornecedor');

  @override
  Future<List<Map<String, dynamic>>> insertVendas(
    List<Map<String, dynamic>> payload,
  ) =>
      _insert('vendas', payload, 'id, legacy_id');

  @override
  Future<List<Map<String, dynamic>>> insertItensVenda(
    List<Map<String, dynamic>> payload,
  ) =>
      _insert('itens_venda', payload, 'id');

  @override
  Future<List<Map<String, dynamic>>> insertParcelas(
    List<Map<String, dynamic>> payload,
  ) =>
      _insert('parcelas', payload, 'id');

  Future<List<Map<String, dynamic>>> _fetchPages(
    Future<dynamic> Function(int from, int to) fetch,
  ) async {
    final rows = <Map<String, dynamic>>[];
    for (var from = 0;; from += _pageSize) {
      final response = await fetch(from, from + _pageSize - 1);
      final page = List<Map<String, dynamic>>.from(response as List);
      rows.addAll(page);
      if (page.length < _pageSize) return rows;
    }
  }

  Future<List<Map<String, dynamic>>> _insert(
    String table,
    List<Map<String, dynamic>> payload,
    String select,
  ) async {
    if (payload.isEmpty) return const [];
    final response = await _client.from(table).insert(payload).select(select);
    return List<Map<String, dynamic>>.from(response as List);
  }
}
