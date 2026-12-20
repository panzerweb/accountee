import 'package:accountee/core/config/database.dart';

abstract class OwnerLocalDatasource {
  Future<OwnerData> createOwner(OwnerTableCompanion owner);
  Future<List<OwnerData>> getOwners();
  Future<OwnerData?> getOwnerById({required int id});
  Future<int> updateOwner({
    required int id,
    required OwnerTableCompanion owner,
  });
  Future<int> deleteOwner({required int id});
}

class OwnerLocalDatasourceImpl implements OwnerLocalDatasource {
  final AppDatabase appDatabase;

  OwnerLocalDatasourceImpl(this.appDatabase);

  @override
  Future<OwnerData> createOwner(OwnerTableCompanion owner) {
    return appDatabase.into(appDatabase.ownerTable).insertReturning(owner);
  }

  @override
  Future<List<OwnerData>> getOwners() {
    final owners = appDatabase.select(appDatabase.ownerTable).get();

    return owners;
  }

  @override
  Future<OwnerData?> getOwnerById({required int id}) {
    final owner = (appDatabase.select(
      appDatabase.ownerTable,
    )..where((table) => table.id.equals(id))).getSingleOrNull();

    return owner;
  }

  @override
  Future<int> updateOwner({
    required int id,
    required OwnerTableCompanion owner,
  }) {
    return (appDatabase.update(
      appDatabase.ownerTable,
    )..where((table) => table.id.equals(id))).write(owner);
  }

  @override
  Future<int> deleteOwner({required int id}) {
    return (appDatabase.delete(
      appDatabase.ownerTable,
    )..where((table) => table.id.equals(id))).go();
  }
}
