import 'dart:async';

import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/config/database_provider.dart';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/data/datasource/owner_local_datasource.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/owner/providers/owner_dependencies.dart';
import 'package:accountee/features/platformaccounts/data/datasource/platform_accounts_local_datasource.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/features/platformaccounts/providers/platform_accounts_dependencies.dart';
import 'package:accountee/features/platforms/data/datasource/platform_local_datasource.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/features/platforms/providers/platform_dependencies.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _timestamp = '2026-12-25T12:13:14.000';
const _platform = PlatformEntity(
  id: 1,
  name: 'Existing platform',
  createdAt: _timestamp,
  updatedAt: _timestamp,
);
final _owner = OwnerEntity(
  id: 1,
  name: 'Existing owner',
  phoneNumber: null,
  email: null,
  createdAt: _timestamp,
  updatedAt: _timestamp,
);

typedef _Fixture = ({
  Future<Object?> Function() initialize,
  Future<Object?> Function() reload,
  AsyncValue<Object?> Function() state,
  Future<bool> Function() create,
  Future<Object?> Function() lookup,
});

void main() {
  for (final module in ['platform', 'owner', 'accounts']) {
    group('$module notifier', () {
      late AppDatabase database;
      late ProviderContainer container;
      late _OperationControl control;
      late _Fixture fixture;
      late bool disposed;

      setUp(() async {
        database = AppDatabase(NativeDatabase.memory());
        await database
            .into(database.platformTable)
            .insert(
              PlatformTableCompanion.insert(platformName: _platform.name),
            );
        await database
            .into(database.ownerTable)
            .insert(OwnerTableCompanion.insert(name: _owner.name));
        control = _OperationControl();
        container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(database),
            platformDataSourceProvider.overrideWithValue(
              _ControlledPlatformDatasource(database, control),
            ),
            ownerDataSourceProvider.overrideWithValue(
              _ControlledOwnerDatasource(database, control),
            ),
            platformAccountsDataSourceProvider.overrideWithValue(
              _ControlledAccountsDatasource(database, control),
            ),
          ],
        );
        disposed = false;
        fixture = _fixture(module, container);
      });

      tearDown(() async {
        if (!disposed) container.dispose();
        await database.close();
      });

      test(
        'rejects writes during initial loading and overlapping writes',
        () async {
          control.readGate = Completer<void>();
          final initial = fixture.initialize();
          expect(fixture.state().isLoading, isTrue);
          expect(await fixture.create(), isFalse);
          expect(control.writes, 0);
          control.readGate!.complete();
          await initial;

          control.writeGate = Completer<void>();
          final pending = fixture.create();
          expect(fixture.state().isLoading, isTrue);
          expect(await fixture.create(), isFalse);
          expect(control.writes, 1);
          control.writeGate!.complete();
          expect(await pending, isTrue);
          expect(fixture.state().hasError, isFalse);
          expect(fixture.state().isLoading, isFalse);
        },
      );

      test('exposes initial read failures and supports reload', () async {
        control.readError = StateError('private read failure');
        await expectLater(
          fixture.initialize(),
          throwsA(isA<LocalDataException>()),
        );
        expect(fixture.state().error, isA<LocalDataException>());
        control.readError = null;
        await fixture.reload();
        expect(fixture.state().hasError, isFalse);
      });

      test('maps write failures and allows a successful retry', () async {
        await fixture.initialize();
        final cause = StateError('private write failure');
        control.writeError = cause;
        expect(await fixture.create(), isFalse);
        expect(
          (fixture.state().error! as LocalDataException).cause,
          same(cause),
        );
        control.writeError = null;
        expect(await fixture.create(), isTrue);
        expect(fixture.state().hasError, isFalse);
      });

      test('exposes a failed refresh after a committed write', () async {
        await fixture.initialize();
        control.readError = StateError('refresh failure');
        expect(await fixture.create(), isFalse);
        expect(fixture.state().error, isA<LocalDataException>());
        control.readError = null;
        await fixture.reload();
        expect(fixture.state().hasError, isFalse);
      });

      test(
        'lookup failures propagate without replacing the list state',
        () async {
          await fixture.initialize();
          final before = fixture.state();
          control.lookupError = StateError('lookup failure');
          await expectLater(
            fixture.lookup(),
            throwsA(isA<LocalDataException>()),
          );
          expect(fixture.state(), same(before));
        },
      );

      test('disposal during a write prevents late state updates', () async {
        await fixture.initialize();
        control.writeGate = Completer<void>();
        final pending = fixture.create();
        container.dispose();
        disposed = true;
        control.writeGate!.complete();
        expect(await pending, isFalse);
      });

      test('disposal during refresh prevents late state updates', () async {
        await fixture.initialize();
        control.readGate = Completer<void>();
        control.readStarted = Completer<void>();
        final pending = fixture.create();
        await control.readStarted!.future;
        container.dispose();
        disposed = true;
        control.readGate!.complete();
        expect(await pending, isFalse);
      });
    });
  }
}

_Fixture _fixture(String module, ProviderContainer container) {
  switch (module) {
    case 'platform':
      return (
        initialize: () => container.read(platformProvider.future),
        reload: () => container.refresh(platformProvider.future),
        state: () => container.read(platformProvider),
        create: () => container
            .read(platformProvider.notifier)
            .createPlatform(
              const PlatformEntity(
                id: 2,
                name: 'New platform',
                createdAt: _timestamp,
                updatedAt: _timestamp,
              ),
            ),
        lookup: () =>
            container.read(platformProvider.notifier).getPlatformById(id: 1),
      );
    case 'owner':
      return (
        initialize: () => container.read(ownerProvider.future),
        reload: () => container.refresh(ownerProvider.future),
        state: () => container.read(ownerProvider),
        create: () => container
            .read(ownerProvider.notifier)
            .createOwner(
              OwnerEntity(
                id: 2,
                name: 'New owner',
                phoneNumber: null,
                email: null,
                createdAt: _timestamp,
                updatedAt: _timestamp,
              ),
            ),
        lookup: () =>
            container.read(ownerProvider.notifier).getOwnerById(id: 1),
      );
    default:
      return (
        initialize: () => container.read(platformAccountsProvider.future),
        reload: () => container.refresh(platformAccountsProvider.future),
        state: () => container.read(platformAccountsProvider),
        create: () => container
            .read(platformAccountsProvider.notifier)
            .createAccount(
              PlatformAccountEntity(
                id: 2,
                platform: _platform,
                owner: _owner,
                password: 'stored-value',
                createdAt: _timestamp,
                updatedAt: _timestamp,
              ),
            ),
        lookup: () => container
            .read(platformAccountsProvider.notifier)
            .getAccountById(id: 1),
      );
  }
}

class _OperationControl {
  Completer<void>? readGate;
  Completer<void>? writeGate;
  Completer<void>? readStarted;
  Object? readError;
  Object? writeError;
  Object? lookupError;
  int writes = 0;

  Future<void> beforeRead() async {
    readStarted?.complete();
    await readGate?.future;
    if (readError case final error?) throw error;
  }

  Future<void> beforeWrite() async {
    writes++;
    await writeGate?.future;
    if (writeError case final error?) throw error;
  }

  void beforeLookup() {
    if (lookupError case final error?) throw error;
  }
}

class _ControlledPlatformDatasource extends PlatformLocalDatasourceImpl {
  final _OperationControl control;
  _ControlledPlatformDatasource(super.appDatabase, this.control);

  @override
  Future<List<PlatformData>> getPlatforms() async {
    await control.beforeRead();
    return super.getPlatforms();
  }

  @override
  Future<PlatformData> createPlatform(PlatformTableCompanion platform) async {
    await control.beforeWrite();
    return super.createPlatform(platform);
  }

  @override
  Future<PlatformData?> getPlatformById({required int id}) {
    control.beforeLookup();
    return super.getPlatformById(id: id);
  }
}

class _ControlledOwnerDatasource extends OwnerLocalDatasourceImpl {
  final _OperationControl control;
  _ControlledOwnerDatasource(super.appDatabase, this.control);

  @override
  Future<List<OwnerData>> getOwners() async {
    await control.beforeRead();
    return super.getOwners();
  }

  @override
  Future<OwnerData> createOwner(OwnerTableCompanion owner) async {
    await control.beforeWrite();
    return super.createOwner(owner);
  }

  @override
  Future<OwnerData?> getOwnerById({required int id}) {
    control.beforeLookup();
    return super.getOwnerById(id: id);
  }
}

class _ControlledAccountsDatasource
    extends PlatformAccountsLocalDatasourceImpl {
  final _OperationControl control;
  _ControlledAccountsDatasource(super.appDatabase, this.control);

  @override
  Future<List<PlatformAccountData>> getAccounts() async {
    await control.beforeRead();
    return super.getAccounts();
  }

  @override
  Future<PlatformAccountData> createAccount(
    PlatformAccountTableCompanion platformAccount,
  ) async {
    await control.beforeWrite();
    return super.createAccount(platformAccount);
  }

  @override
  Future<PlatformAccountData?> getAccountById({required int id}) {
    control.beforeLookup();
    return super.getAccountById(id: id);
  }
}
