import 'dart:async';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/data/repository/platform_accounts_local_repository.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/providers/platform_accounts_dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlatformAccountsNotifier
    extends AsyncNotifier<List<PlatformAccountEntity>> {
  PlatformAccountsLocalRepository get repository =>
      ref.read(platformAccountsRepositoryProvider);

  @override
  Future<List<PlatformAccountEntity>> build() async {
    final repository = ref.watch(platformAccountsRepositoryProvider);
    return List.unmodifiable(await repository.getAccounts());
  }

  Future<bool> createAccount(AccountPayload platformAccount) async {
    return _mutate(() => repository.createAccount(platformAccount));
  }

  Future<PlatformAccountEntity?> getAccountById({required int id}) async {
    return repository.getAccountById(id: id);
  }

  Future<List<PlatformAccountEntity>> getAccountsByPlatform({
    required int platformId,
  }) async {
    return List.unmodifiable(
      await repository.getAccountsByPlatform(platformId: platformId),
    );
  }

  Future<List<PlatformAccountEntity>> getAccountsByOwner({
    required int ownerId,
  }) async {
    return List.unmodifiable(
      await repository.getAccountsByOwner(ownerId: ownerId),
    );
  }

  Future<bool> updatePlatformAccount({
    required int id,
    required AccountPayload platformAccount,
  }) async {
    return _mutate(
      () => repository.updatePlatformAccount(
        id: id,
        platformAccount: platformAccount,
      ),
    );
  }

  Future<bool> deletePlatformAccount({required int id}) async {
    return _mutate(() => repository.deletePlatformAccount(id: id));
  }

  Future<bool> _mutate(Future<void> Function() operation) async {
    if (state.isLoading) return false;

    var isDisposed = false;
    ref.onDispose(() => isDisposed = true);
    final repository = this.repository;

    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => LocalErrorMapper.guard(() async {
        await operation();
        return List<PlatformAccountEntity>.unmodifiable(
          await repository.getAccounts(),
        );
      }),
    );

    if (isDisposed) return false;
    state = result;
    return !result.hasError;
  }
}
