import 'package:accountee/core/config/database.dart';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/data/repository/owner_local_repository.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/platformaccounts/data/datasource/platform_accounts_local_datasource.dart';
import 'package:accountee/features/platformaccounts/data/mapper/platform_account_dto_mapper.dart';
import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/data/repository/platform_accounts_local_repository.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platforms/data/repository/platform_local_repository.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';

class PlatformAccountsLocalRepositoryImpl
    implements PlatformAccountsLocalRepository {
  final PlatformAccountsLocalDatasource datasource;
  final PlatformLocalRepository platformRepository;
  final OwnerLocalRepository ownerRepository;

  PlatformAccountsLocalRepositoryImpl({
    required this.datasource,
    required this.platformRepository,
    required this.ownerRepository,
  });

  @override
  Future<PlatformAccountEntity> createAccount(AccountPayload platformAccount) {
    return LocalErrorMapper.guard(() async {
      final result = await datasource.createAccount(
        platformAccount.toTableCompanion(
          platform: platformAccount.platform,
          owner: platformAccount.owner,
        ),
      );
      return (await _toEntities([result])).single;
    });
  }

  @override
  Future<List<PlatformAccountEntity>> getAccounts() {
    return LocalErrorMapper.guard(() async {
      return _toEntities(await datasource.getAccounts());
    });
  }

  @override
  Future<PlatformAccountEntity?> getAccountById({required int id}) {
    return LocalErrorMapper.guard(() async {
      final result = await datasource.getAccountById(id: id);
      if (result == null) return null;
      return (await _toEntities([result])).single;
    });
  }

  @override
  Future<List<PlatformAccountEntity>> getAccountsByPlatform({
    required int platformId,
  }) {
    return LocalErrorMapper.guard(() async {
      return _toEntities(
        await datasource.getAccountsByPlatform(platformId: platformId),
      );
    });
  }

  @override
  Future<List<PlatformAccountEntity>> getAccountsByOwner({
    required int ownerId,
  }) {
    return LocalErrorMapper.guard(() async {
      return _toEntities(await datasource.getAccountsByOwner(ownerId: ownerId));
    });
  }

  @override
  Future<int> updatePlatformAccount({
    required int id,
    required AccountPayload platformAccount,
  }) {
    return LocalErrorMapper.guard(
      () => datasource.updatePlatformAccount(
        id: id,
        platformAccount: platformAccount.toTableCompanion(
          platform: platformAccount.platform,
          owner: platformAccount.owner,
        ),
      ),
    );
  }

  @override
  Future<int> deletePlatformAccount({required int id}) {
    return LocalErrorMapper.guard(
      () => datasource.deletePlatformAccount(id: id),
    );
  }

  Future<List<PlatformAccountEntity>> _toEntities(
    List<PlatformAccountData> results,
  ) async {
    // Cache only for this operation so later reads see related-record changes.
    final platforms = <int, PlatformEntity>{};
    final owners = <int, OwnerEntity>{};
    final accounts = <PlatformAccountEntity>[];

    for (final result in results) {
      final platform =
          platforms[result.platformId] ??
          await platformRepository.getPlatformById(id: result.platformId);
      final owner =
          owners[result.ownerId] ??
          await ownerRepository.getOwnerById(id: result.ownerId);

      if (platform == null || owner == null) {
        throw const LocalDataException(
          'An account is missing its related platform or owner.',
        );
      }

      platforms[result.platformId] = platform;
      owners[result.ownerId] = owner;
      accounts.add(result.toEntity(platform: platform, owner: owner));
    }

    return accounts;
  }
}
