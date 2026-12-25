import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final platformAccountsProvider =
    AsyncNotifierProvider<
      PlatformAccountsNotifier,
      List<PlatformAccountEntity>
    >(PlatformAccountsNotifier.new);

// Computed values from the main provider
final platformAccountCountProvider = Provider<AsyncValue<int>>((ref) {
  return ref
      .watch(platformAccountsProvider)
      .whenData((platforms) => platforms.length);
});

final hasPlatformsAccountsProvider = Provider<AsyncValue<bool>>((ref) {
  return ref
      .watch(platformAccountCountProvider)
      .whenData((platform) => platform > 0);
});
