import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/data/datasource/owner_local_datasource.dart';
import 'package:accountee/features/owner/data/mapper/owner_dto_mapper.dart';
import 'package:accountee/features/owner/data/models/owner_payload.dart';
import 'package:accountee/features/owner/data/repository/owner_local_repository.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';

class OwnerLocalRepositoryImpl implements OwnerLocalRepository {
  final OwnerLocalDatasource datasource;

  OwnerLocalRepositoryImpl({required this.datasource});

  @override
  Future<OwnerEntity> createOwner(OwnerPayload owner) {
    return LocalErrorMapper.guard(() async {
      final result = await datasource.createOwner(owner.toTableCompanion());
      return result.toEntity();
    });
  }

  @override
  Future<List<OwnerEntity>> getOwners() {
    return LocalErrorMapper.guard(() async {
      final results = await datasource.getOwners();
      return results.map((result) => result.toEntity()).toList();
    });
  }

  @override
  Future<OwnerEntity?> getOwnerById({required int id}) {
    return LocalErrorMapper.guard(() async {
      final result = await datasource.getOwnerById(id: id);
      return result?.toEntity();
    });
  }

  @override
  Future<int> updateOwner({required int id, required OwnerPayload owner}) {
    return LocalErrorMapper.guard(
      () => datasource.updateOwner(id: id, owner: owner.toTableCompanion()),
    );
  }

  @override
  Future<int> deleteOwner({required int id}) {
    return LocalErrorMapper.guard(() => datasource.deleteOwner(id: id));
  }
}
