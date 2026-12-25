import 'package:accountee/core/config/database.dart';
import 'package:accountee/features/platforms/data/model/platform_payload.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:drift/drift.dart';

extension PlatformDtoMapper on PlatformData {
  PlatformEntity toEntity() {
    return PlatformEntity(
      id: id,
      name: platformName,
      createdAt: createdAt.toIso8601String(),
      updatedAt: updatedAt.toIso8601String(),
    );
  }
}

extension PlatformTableCompanionMapper on PlatformEntity {
  PlatformTableCompanion toTableCompanion() {
    return PlatformTableCompanion(
      id: Value(id),
      platformName: Value(name),
      createdAt: Value(DateTime.parse(createdAt)),
      updatedAt: Value(DateTime.parse(updatedAt)),
    );
  }
}

extension PlatformPayloadMapper on PlatformPayload {
  PlatformTableCompanion toTableCompanion() {
    return PlatformTableCompanion(platformName: Value(name));
  }
}
