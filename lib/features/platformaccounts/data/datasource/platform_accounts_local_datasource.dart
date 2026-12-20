import 'package:accountee/core/config/database.dart';

abstract class PlatformAccountsLocalDatasource {
  Future<PlatformAccountData> createAccount(
    PlatformAccountTableCompanion platformAccount,
  );
  Future<List<PlatformAccountData>> getAccounts();
  Future<PlatformAccountData?> getAccountById({required int id});
  Future<List<PlatformAccountData>> getAccountsByPlatform({
    required int platformId,
  });
  Future<List<PlatformAccountData>> getAccountsByOwner({required int ownerId});
  Future<int> updatePlatformAccount({
    required int id,
    required PlatformAccountTableCompanion platformAccount,
  });
  Future<int> deletePlatformAccount({required int id});
}

class PlatformAccountsLocalDatasourceImpl
    implements PlatformAccountsLocalDatasource {
  final AppDatabase appDatabase;

  PlatformAccountsLocalDatasourceImpl(this.appDatabase);

  @override
  Future<PlatformAccountData> createAccount(
    PlatformAccountTableCompanion platformAccount,
  ) {
    return appDatabase
        .into(appDatabase.platformAccountTable)
        .insertReturning(platformAccount);
  }

  @override
  Future<List<PlatformAccountData>> getAccounts() {
    final platformAccounts = appDatabase
        .select(appDatabase.platformAccountTable)
        .get();

    return platformAccounts;
  }

  @override
  Future<PlatformAccountData?> getAccountById({required int id}) {
    final platformAccount = (appDatabase.select(
      appDatabase.platformAccountTable,
    )..where((table) => table.id.equals(id))).getSingleOrNull();

    return platformAccount;
  }

  @override
  Future<List<PlatformAccountData>> getAccountsByOwner({required int ownerId}) {
    return (appDatabase.select(
      appDatabase.platformAccountTable,
    )..where((table) => table.ownerId.equals(ownerId))).get();
  }

  @override
  Future<List<PlatformAccountData>> getAccountsByPlatform({
    required int platformId,
  }) {
    return (appDatabase.select(
      appDatabase.platformAccountTable,
    )..where((table) => table.platformId.equals(platformId))).get();
  }

  @override
  Future<int> updatePlatformAccount({
    required int id,
    required PlatformAccountTableCompanion platformAccount,
  }) {
    return (appDatabase.update(
      appDatabase.platformAccountTable,
    )..where((table) => table.id.equals(id))).write(platformAccount);
  }

  @override
  Future<int> deletePlatformAccount({required int id}) {
    return (appDatabase.delete(
      appDatabase.platformAccountTable,
    )..where((table) => table.id.equals(id))).go();
  }
}
