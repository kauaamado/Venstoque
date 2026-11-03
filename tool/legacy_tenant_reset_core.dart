import 'legacy_migration_core.dart';

/// Projetos em que o reset de tenant é permitido (Dev e Supabase local).
const Set<String> rehearsalProjectRefs = {'lztaijxiywgsgazyhtiq', 'local'};

/// Ordem de exclusão respeitando as chaves estrangeiras.
const List<String> legacyTenantResetOrder = [
  'parcelas',
  'itens_venda',
  'vendas',
  'produtos',
  'clientes',
];

abstract interface class LegacyTenantResetGateway {
  Future<int> deleteByEmpresa(String table, String empresaId);
}

Future<Map<String, int>> resetLegacyTenant({
  required LegacyTenantResetGateway gateway,
  required String projectRef,
  required String empresaId,
}) async {
  if (!rehearsalProjectRefs.contains(projectRef)) {
    throw LegacyMigrationException(
      'Reset permitido só nos ambientes de ensaio; projeto atual: $projectRef.',
    );
  }
  if (!_isUuid(empresaId)) {
    throw LegacyMigrationException('Informe um UUID válido em --empresa-id.');
  }
  final counts = <String, int>{};
  for (final table in legacyTenantResetOrder) {
    counts[table] = await gateway.deleteByEmpresa(table, empresaId);
  }
  return counts;
}

bool _isUuid(String value) => RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);
