import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';

abstract class PlatformAccountsLocalRepository {
  Future<PlatformAccountEntity> createAccount(AccountPayload platformAccount);
  Future<List<PlatformAccountEntity>> getAccounts();
  Future<PlatformAccountEntity?> getAccountById({required int id});
  Future<List<PlatformAccountEntity>> getAccountsByPlatform({
    required int platformId,
  });
  Future<List<PlatformAccountEntity>> getAccountsByOwner({
    required int ownerId,
  });
  Future<int> updatePlatformAccount({
    required int id,
    required AccountPayload platformAccount,
  });
  Future<int> deletePlatformAccount({required int id});
}
