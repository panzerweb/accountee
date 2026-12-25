import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/platforms/data/datasource/platform_local_datasource.dart';
import 'package:accountee/features/platforms/data/mapper/platform_dto_mapper.dart';
import 'package:accountee/features/platforms/data/model/platform_payload.dart';
import 'package:accountee/features/platforms/data/repository/platform_local_repository.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';

class PlatformLocalRepositoryimpl implements PlatformLocalRepository {
  final PlatformLocalDatasource datasource;

  PlatformLocalRepositoryimpl({required this.datasource});

  @override
  Future<PlatformEntity> createPlatform(PlatformPayload platform) {
    return LocalErrorMapper.guard(() async {
      final result = await datasource.createPlatform(
        platform.toTableCompanion(),
      );
      return result.toEntity();
    });
  }

  @override
  Future<List<PlatformEntity>> getPlatforms() {
    return LocalErrorMapper.guard(() async {
      final results = await datasource.getPlatforms();
      return results.map((result) => result.toEntity()).toList();
    });
  }

  @override
  Future<PlatformEntity?> getPlatformById({required int id}) {
    return LocalErrorMapper.guard(() async {
      final result = await datasource.getPlatformById(id: id);
      return result?.toEntity();
    });
  }

  @override
  Future<int> updatePlatform({
    required int id,
    required PlatformPayload platform,
  }) {
    return LocalErrorMapper.guard(
      () => datasource.updatePlatform(
        id: id,
        platform: platform.toTableCompanion(),
      ),
    );
  }

  @override
  Future<int> deletePlatform({required int id}) {
    return LocalErrorMapper.guard(() => datasource.deletePlatform(id: id));
  }
}
