import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/config/database_provider.dart';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/data/mapper/owner_dto_mapper.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/owner/providers/owner_dependencies.dart';
import 'package:accountee/features/platformaccounts/data/mapper/platform_account_dto_mapper.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/features/platformaccounts/providers/platform_accounts_dependencies.dart';
import 'package:accountee/features/platforms/data/mapper/platform_dto_mapper.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/features/platforms/providers/platform_dependencies.dart';
import 'package:drift/drift.dart' show InvalidDataException, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  Future<PlatformEntity> createPlatform(String name) => container
      .read(platformRepositoryProvider)
      .createPlatform(PlatformTableCompanion.insert(platformName: name));

  Future<OwnerEntity> createOwner(String name) => container
      .read(ownerRepositoryProvider)
      .createOwner(OwnerTableCompanion.insert(name: name));

  Future<PlatformAccountEntity> createAccount(int platformId, int ownerId) =>
      container
          .read(platformAccountsRepositoryProvider)
          .createAccount(
            PlatformAccountTableCompanion.insert(
              platformId: platformId,
              ownerId: ownerId,
              passwordEncrypted: 'existing-stored-value',
            ),
          );

  test(
    'repositories support CRUD, filters, and fresh related entities',
    () async {
      final platforms = container.read(platformRepositoryProvider);
      final owners = container.read(ownerRepositoryProvider);
      final accounts = container.read(platformAccountsRepositoryProvider);
      final p1 = await createPlatform('First');
      final p2 = await createPlatform('Second');
      final o1 = await createOwner('First owner');
      final o2 = await createOwner('Second owner');
      final a1 = await createAccount(p1.id, o1.id);
      final a2 = await createAccount(p1.id, o1.id);
      final a3 = await createAccount(p2.id, o2.id);

      expect((await accounts.getAccounts()).length, 3);
      expect(
        (await accounts.getAccountsByPlatform(
          platformId: p1.id,
        )).map((a) => a.id),
        unorderedEquals([a1.id, a2.id]),
      );
      expect(
        (await accounts.getAccountsByOwner(ownerId: o2.id)).single.id,
        a3.id,
      );
      final related = await accounts.getAccountsByOwner(ownerId: o1.id);
      expect(related.first.platform, same(related.last.platform));
      expect(related.first.owner, same(related.last.owner));

      expect(
        await platforms.updatePlatform(
          id: p1.id,
          platform: const PlatformTableCompanion(
            platformName: Value('Renamed'),
          ),
        ),
        1,
      );
      expect(
        await owners.updateOwner(
          id: o1.id,
          owner: const OwnerTableCompanion(name: Value('Updated owner')),
        ),
        1,
      );
      final fresh = (await accounts.getAccountById(id: a1.id))!;
      expect(fresh.platform.name, 'Renamed');
      expect(fresh.owner.name, 'Updated owner');

      expect(
        await accounts.updatePlatformAccount(
          id: a1.id,
          platformAccount: PlatformAccountTableCompanion(
            platformId: Value(p2.id),
            ownerId: Value(o2.id),
            username: const Value('updated'),
            email: const Value('account@example.com'),
            platformCodesEncrypted: const Value('stored-codes'),
          ),
        ),
        1,
      );
      final updated = (await accounts.getAccountById(id: a1.id))!;
      expect(updated.platform.id, p2.id);
      expect(updated.owner.id, o2.id);
      expect(updated.username, 'updated');
      expect(updated.password, 'existing-stored-value');

      await accounts.updatePlatformAccount(
        id: a1.id,
        platformAccount: const PlatformAccountTableCompanion(
          username: Value(null),
          email: Value(null),
          platformCodesEncrypted: Value(null),
        ),
      );
      final cleared = (await accounts.getAccountById(id: a1.id))!;
      expect(cleared.username, isNull);
      expect(cleared.email, isNull);
      expect(cleared.platformCodes, isNull);

      for (final account in [a1, a2, a3]) {
        expect(await accounts.deletePlatformAccount(id: account.id), 1);
      }
      expect(await owners.deleteOwner(id: o1.id), 1);
      expect(await platforms.deletePlatform(id: p1.id), 1);
      expect(await owners.getOwnerById(id: o1.id), isNull);
      expect(await platforms.getPlatformById(id: p1.id), isNull);
      expect(await accounts.getAccounts(), isEmpty);
    },
  );

  test(
    'missing IDs keep nullable lookups and zero affected-row semantics',
    () async {
      final platforms = container.read(platformRepositoryProvider);
      final owners = container.read(ownerRepositoryProvider);
      final accounts = container.read(platformAccountsRepositoryProvider);
      expect(await platforms.getPlatformById(id: 999), isNull);
      expect(await owners.getOwnerById(id: 999), isNull);
      expect(await accounts.getAccountById(id: 999), isNull);
      expect(await accounts.getAccountsByPlatform(platformId: 999), isEmpty);
      expect(await accounts.getAccountsByOwner(ownerId: 999), isEmpty);
      expect(
        await platforms.updatePlatform(
          id: 999,
          platform: const PlatformTableCompanion(
            platformName: Value('Missing'),
          ),
        ),
        0,
      );
      expect(
        await owners.updateOwner(
          id: 999,
          owner: const OwnerTableCompanion(name: Value('Missing')),
        ),
        0,
      );
      expect(
        await accounts.updatePlatformAccount(
          id: 999,
          platformAccount: const PlatformAccountTableCompanion(
            username: Value('Missing'),
          ),
        ),
        0,
      );
      expect(await platforms.deletePlatform(id: 999), 0);
      expect(await owners.deleteOwner(id: 999), 0);
      expect(await accounts.deletePlatformAccount(id: 999), 0);
    },
  );

  test(
    'entity mappers round-trip timestamps, relations, and nullable fields',
    () async {
      final platform = await createPlatform('Round trip');
      final owner = await createOwner('Owner');
      final account = await createAccount(platform.id, owner.id);

      expect(
        platform.toTableCompanion().createdAt.value,
        DateTime.parse(platform.createdAt),
      );
      expect(
        owner.toTableCompanion().updatedAt.value,
        DateTime.parse(owner.updatedAt),
      );
      expect(owner.toTableCompanion().phoneNumber, const Value<String?>(null));
      expect(owner.toTableCompanion().email, const Value<String?>(null));
      final companion = account.toTableCompanion();
      expect(companion.platformId.value, platform.id);
      expect(companion.ownerId.value, owner.id);
      expect(companion.passwordEncrypted.value, account.password);
      expect(companion.email, const Value<String?>(null));
      expect(companion.createdAt.value, DateTime.parse(account.createdAt));
      final loaded = await container
          .read(platformAccountsRepositoryProvider)
          .getAccountById(id: account.id);
      expect(loaded!.createdAt, account.createdAt);

      final timestamp = DateTime(2026, 12, 25, 12, 13, 14, 123, 456);
      final data = PlatformData(
        id: 42,
        platformName: 'Precise',
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      expect(data.toEntity().toTableCompanion().createdAt.value, timestamp);
    },
  );

  test(
    'repositories map validation and SQLite errors without losing causes',
    () async {
      final platforms = container.read(platformRepositoryProvider);
      final owners = container.read(ownerRepositoryProvider);
      final accounts = container.read(platformAccountsRepositoryProvider);
      final platform = await createPlatform('Unique');
      final owner = await createOwner('Owner');
      await createAccount(platform.id, owner.id);

      final sqliteFailure = isA<LocalDataException>().having(
        (error) => error.cause,
        'original cause',
        isA<SqliteException>(),
      );
      await expectLater(createPlatform('Unique'), throwsA(sqliteFailure));
      await expectLater(
        owners.createOwner(
          OwnerTableCompanion.insert(id: Value(owner.id), name: 'Duplicate ID'),
        ),
        throwsA(sqliteFailure),
      );
      await expectLater(createAccount(999, owner.id), throwsA(sqliteFailure));
      await expectLater(
        createAccount(platform.id, 999),
        throwsA(sqliteFailure),
      );
      await expectLater(
        platforms.deletePlatform(id: platform.id),
        throwsA(sqliteFailure),
      );
      await expectLater(
        owners.deleteOwner(id: owner.id),
        throwsA(sqliteFailure),
      );
      await expectLater(
        accounts.updatePlatformAccount(
          id: (await accounts.getAccounts()).single.id,
          platformAccount: const PlatformAccountTableCompanion(
            ownerId: Value(999),
          ),
        ),
        throwsA(sqliteFailure),
      );
      await expectLater(
        owners.createOwner(const OwnerTableCompanion()),
        throwsA(
          isA<LocalDataException>().having(
            (error) => error.cause,
            'validation cause',
            isA<InvalidDataException>(),
          ),
        ),
      );
      expect((await accounts.getAccounts()).length, 1);
    },
  );

  test(
    'missing related records fail explicitly instead of dropping accounts',
    () async {
      final platform = await createPlatform('Platform');
      final owner = await createOwner('Owner');
      await createAccount(platform.id, owner.id);
      await database.customStatement('PRAGMA foreign_keys = OFF');
      await (database.delete(
        database.ownerTable,
      )..where((table) => table.id.equals(owner.id))).go();

      await expectLater(
        container.read(platformAccountsRepositoryProvider).getAccounts(),
        throwsA(
          isA<LocalDataException>().having(
            (error) => error.message,
            'message',
            contains('missing its related'),
          ),
        ),
      );
    },
  );

  test(
    'providers expose immutable state, CRUD refreshes, errors, and retries',
    () async {
      await Future.wait([
        container.read(platformProvider.future),
        container.read(ownerProvider.future),
        container.read(platformAccountsProvider.future),
      ]);
      const timestamp = '2026-12-25T12:13:14.000';
      const platform = PlatformEntity(
        id: 1,
        name: 'Platform',
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      final owner = OwnerEntity(
        id: 1,
        name: 'Owner',
        phoneNumber: null,
        email: null,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      final platformNotifier = container.read(platformProvider.notifier);
      final ownerNotifier = container.read(ownerProvider.notifier);
      final accountNotifier = container.read(platformAccountsProvider.notifier);
      expect(await platformNotifier.createPlatform(platform), isTrue);
      expect(await ownerNotifier.createOwner(owner), isTrue);
      final account = PlatformAccountEntity(
        id: 1,
        platform: platform,
        owner: owner,
        password: 'stored-value',
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      expect(await accountNotifier.createAccount(account), isTrue);
      expect(
        container.read(platformProvider).requireValue.single.name,
        'Platform',
      );
      expect(container.read(ownerProvider).requireValue.single.name, 'Owner');
      expect(
        container.read(platformAccountsProvider).requireValue.single.id,
        1,
      );
      expect(
        () => container.read(ownerProvider).requireValue.clear(),
        throwsUnsupportedError,
      );
      expect(
        () => container.read(platformProvider).requireValue.clear(),
        throwsUnsupportedError,
      );
      expect(
        () => container.read(platformAccountsProvider).requireValue.clear(),
        throwsUnsupportedError,
      );

      final before = container.read(platformAccountsProvider);
      expect(await accountNotifier.getAccountsByOwner(ownerId: 999), isEmpty);
      expect(
        (await accountNotifier.getAccountsByPlatform(platformId: 1)).single.id,
        1,
      );
      expect((await accountNotifier.getAccountById(id: 1))!.id, 1);
      expect(container.read(platformAccountsProvider), same(before));

      expect(await ownerNotifier.deleteOwner(id: 1), isFalse);
      expect(container.read(ownerProvider).error, isA<LocalDataException>());
      expect(await platformNotifier.deletePlatform(id: 1), isFalse);
      expect(container.read(platformProvider).error, isA<LocalDataException>());
      expect(await accountNotifier.createAccount(account), isFalse);
      expect(
        container.read(platformAccountsProvider).error,
        isA<LocalDataException>(),
      );

      expect(
        await accountNotifier.updatePlatformAccount(
          id: 1,
          platformAccount: account,
        ),
        isTrue,
      );
      expect(await accountNotifier.deletePlatformAccount(id: 1), isTrue);
      expect(await ownerNotifier.updateOwner(id: 1, owner: owner), isTrue);
      expect(
        await platformNotifier.updatePlatform(id: 1, platform: platform),
        isTrue,
      );
      expect(await ownerNotifier.deleteOwner(id: 1), isTrue);
      expect(await platformNotifier.deletePlatform(id: 1), isTrue);
      expect(container.read(platformAccountsProvider).requireValue, isEmpty);
      expect(container.read(ownerProvider).requireValue, isEmpty);
      expect(container.read(platformProvider).requireValue, isEmpty);
    },
  );
}
