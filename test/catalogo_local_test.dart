import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:venstoque/models/local/catalogo_model.dart';
import 'package:venstoque/models/sync_report.dart';
import 'package:venstoque/providers/auth_controller.dart';
import 'package:venstoque/services/auth_gateway.dart';
import 'package:venstoque/services/local_database.dart';
import 'package:venstoque/services/session_coordinator.dart';
import 'package:venstoque/services/sync_gateway.dart';

void main() {
  late Directory directory;
  late Isar isar;

  setUp(() async {
    await Isar.initializeIsarCore(download: true);
    directory = await Directory.systemTemp.createTemp('venstoque_fornecedor_');
    isar = await LocalDatabase.init(directory: directory.path);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test('persiste e relê um CatalogoLocal com os defaults', () async {
    final fornecedor = CatalogoLocal()
      ..tipo = 'fornecedores'
      ..empresaId = 'empresa-1'
      ..nome = 'Rasha'
      ..nomeChave = 'rasha';
    final id = await isar.writeTxn(() => isar.catalogoLocals.put(fornecedor));

    final saved = await isar.catalogoLocals.get(id);
    expect(saved?.nome, 'Rasha');
    expect(saved?.nomeChave, 'rasha');
    expect(saved?.supabaseId, isNull);
    expect(saved?.rowVersion, 0);
    expect(saved?.syncPending, isFalse);
    expect(saved?.pendingDelete, isFalse);
  });

  test('LocalDatabase.schemas inclui CatalogoLocalSchema', () {
    expect(LocalDatabase.schemas, contains(CatalogoLocalSchema));
  });

  test('logout limpa os fornecedores só da empresa atual', () async {
    await isar.writeTxn(() => isar.catalogoLocals.putAll([
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = 'empresa-1'
            ..nome = 'A'
            ..nomeChave = 'a',
          CatalogoLocal()
            ..tipo = 'fornecedores'
            ..empresaId = 'empresa-2'
            ..nome = 'B'
            ..nomeChave = 'b',
        ]));
    final auth = AuthController(_FakeAuthGateway());
    addTearDown(auth.dispose);
    final coordinator = SessionCoordinator(
      isar: isar,
      tenantId: 'empresa-1',
      syncGateway: _FakeSyncGateway(),
      authController: auth,
    );

    final result = await coordinator.signOut(force: true);

    expect(result, LogoutResult.signedOut);
    final remaining = await isar.catalogoLocals.where().findAll();
    expect(remaining.map((item) => item.empresaId), ['empresa-2']);
  });
}

class _FakeAuthGateway implements AuthGateway {
  @override
  User? get currentUser => null;

  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  Future<User> signIn({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<User?> refreshSession() async => null;

  @override
  Future<void> signOut() async {}
}

class _FakeSyncGateway implements SyncGateway {
  @override
  Future<SyncReport> syncAll() => throw UnimplementedError();

  @override
  Future<SyncReport> syncCustomersFromServer() => throw UnimplementedError();

  @override
  Future<SyncReport> syncProductsFromServer() => throw UnimplementedError();

  @override
  Future<SyncReport> syncSalesFromServer() => throw UnimplementedError();
}
