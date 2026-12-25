import 'package:accountee/features/platforms/data/model/platform_payload.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';

abstract class PlatformLocalRepository {
  Future<PlatformEntity> createPlatform(PlatformPayload platform);
  Future<List<PlatformEntity>> getPlatforms();
  Future<PlatformEntity?> getPlatformById({required int id});
  Future<int> updatePlatform({
    required int id,
    required PlatformPayload platform,
  });
  Future<int> deletePlatform({required int id});
}
