import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/utils/formatters.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';

extension PlatformDtoMapper on PlatformData {
  PlatformEntity toEntity() {
    return PlatformEntity(
      id: id,
      name: platformName,
      createdAt: Formatters.dateTime(createdAt),
      updatedAt: Formatters.dateTime(updatedAt),
    );
  }
}
