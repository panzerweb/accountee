import 'package:accountee/core/config/database.dart';

abstract class PlatformLocalDatasource {
  Future<PlatformData> createPlatform(PlatformTableCompanion platform);
  Future<List<PlatformData>> getPlatforms();
  Future<PlatformData?> getPlatformById({required int id});
  Future<int> updatePlatform({
    required int id,
    required PlatformTableCompanion platform,
  });
  Future<int> deletePlatform({required int id});
}

class PlatformLocalDatasourceImpl implements PlatformLocalDatasource {
  final AppDatabase appDatabase;

  PlatformLocalDatasourceImpl(this.appDatabase);

  @override
  Future<PlatformData> createPlatform(PlatformTableCompanion platform) {
    return appDatabase
        .into(appDatabase.platformTable)
        .insertReturning(platform);
  }

  @override
  Future<List<PlatformData>> getPlatforms() {
    final platforms = appDatabase.select(appDatabase.platformTable).get();

    return platforms;
  }

  @override
  Future<PlatformData?> getPlatformById({required int id}) {
    final platform = (appDatabase.select(
      appDatabase.platformTable,
    )..where((table) => table.id.equals(id))).getSingleOrNull();

    return platform;
  }

  @override
  Future<int> updatePlatform({
    required int id,
    required PlatformTableCompanion platform,
  }) {
    return (appDatabase.update(
      appDatabase.platformTable,
    )..where((table) => table.id.equals(id))).write(platform);
  }

  @override
  Future<int> deletePlatform({required int id}) {
    return (appDatabase.delete(
      appDatabase.platformTable,
    )..where((table) => table.id.equals(id))).go();
  }
}
