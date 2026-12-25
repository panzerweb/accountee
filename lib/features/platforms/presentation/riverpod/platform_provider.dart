import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final platformProvider =
    AsyncNotifierProvider<PlatformNotifier, List<PlatformEntity>>(
      PlatformNotifier.new,
    );

// Computed values from the main platform provider
final platformCountProviders = Provider<AsyncValue<int>>((ref) {
  return ref.watch(platformProvider).whenData((platforms) => platforms.length);
});

final hasPlatformsProvider = Provider<AsyncValue<bool>>((ref) {
  return ref.watch(platformCountProviders).whenData((platform) => platform > 0);
});
