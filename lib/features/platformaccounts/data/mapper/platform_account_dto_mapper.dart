import 'package:accountee/core/config/database.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:drift/drift.dart';

extension PlatformAccountDtoMapper on PlatformAccountData {
  PlatformAccountEntity toEntity({
    required PlatformEntity platform,
    required OwnerEntity owner,
  }) {
    return PlatformAccountEntity(
      id: id,
      platform: platform,
      owner: owner,
      username: username,
      email: email,
      password: passwordEncrypted,
      platformCodes: platformCodesEncrypted,
      createdAt: createdAt.toIso8601String(),
      updatedAt: updatedAt.toIso8601String(),
    );
  }
}

extension PlatformAccountTableCompanionMapper on PlatformAccountEntity {
  PlatformAccountTableCompanion toTableCompanion() {
    return PlatformAccountTableCompanion(
      id: Value(id),
      platformId: Value(platform.id),
      ownerId: Value(owner.id),
      username: Value(username),
      email: Value(email),
      passwordEncrypted: Value(password),
      platformCodesEncrypted: Value(platformCodes),
      createdAt: Value(DateTime.parse(createdAt)),
      updatedAt: Value(DateTime.parse(updatedAt)),
    );
  }
}

extension PlatformAccountPayloadMapper on AccountPayload {
  PlatformAccountTableCompanion toTableCompanion({
    required PlatformEntity platform,
    required OwnerEntity owner,
  }) {
    return PlatformAccountTableCompanion(
      platformId: Value(platform.id),
      ownerId: Value(owner.id),
      username: Value(username),
      email: Value(email),
      passwordEncrypted: Value(password),
      platformCodesEncrypted: Value(platformCodes),
    );
  }
}
