import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';

class AccountPayload {
  final PlatformEntity platform;
  final OwnerEntity owner;
  final String? username;
  final String? email;
  final String password;
  final String? platformCodes;

  AccountPayload({
    required this.platform,
    required this.owner,
    this.username,
    this.email,
    required this.password,
    this.platformCodes,
  });
}
