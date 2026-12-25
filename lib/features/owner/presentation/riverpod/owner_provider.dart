import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ownerProvider = AsyncNotifierProvider<OwnerNotifier, List<OwnerEntity>>(
  OwnerNotifier.new,
);

// Computed values
final ownerAccountCountProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(ownerProvider).whenData((platforms) => platforms.length);
});

final hasOwnwerAccountsProvider = Provider<AsyncValue<bool>>((ref) {
  return ref
      .watch(ownerAccountCountProvider)
      .whenData((platform) => platform > 0);
});
