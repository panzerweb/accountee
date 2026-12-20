import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/utils/formatters.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';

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
      createdAt: Formatters.dateTime(createdAt),
      updatedAt: Formatters.dateTime(updatedAt),
    );
  }
}
