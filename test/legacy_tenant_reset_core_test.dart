import 'package:flutter_test/flutter_test.dart';

import '../tool/legacy_migration_core.dart';
import '../tool/legacy_tenant_reset_core.dart';

class _FakeGateway implements LegacyTenantResetGateway {
  final calls = <String>[];

  @override
  Future<int> deleteByEmpresa(String table, String empresaId) async {
    calls.add(table);
    return calls.length;
  }
}

const _empresaId = '00000000-0000-4000-8000-000000000001';

void main() {
  test('apaga na ordem de dependência em ambiente de ensaio', () async {
    final gateway = _FakeGateway();
    final counts = await resetLegacyTenant(
      gateway: gateway,
      projectRef: 'local',
      empresaId: _empresaId,
    );
    expect(gateway.calls, legacyTenantResetOrder);
    expect(counts.keys.toList(), legacyTenantResetOrder);
    expect(counts['parcelas'], 1);
    expect(counts['clientes'], 5);
  });

  test('recusa projeto fora dos ambientes de ensaio sem chamar o gateway',
      () async {
    final gateway = _FakeGateway();
    await expectLater(
      resetLegacyTenant(
        gateway: gateway,
        projectRef: 'prodref123',
        empresaId: _empresaId,
      ),
      throwsA(isA<LegacyMigrationException>()),
    );
    expect(gateway.calls, isEmpty);
  });

  test('recusa empresaId inválido sem chamar o gateway', () async {
    final gateway = _FakeGateway();
    await expectLater(
      resetLegacyTenant(
        gateway: gateway,
        projectRef: 'local',
        empresaId: 'abc',
      ),
      throwsA(isA<LegacyMigrationException>()),
    );
    expect(gateway.calls, isEmpty);
  });
}
