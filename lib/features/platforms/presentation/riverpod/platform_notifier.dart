import 'dart:async';

import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/platforms/data/model/platform_payload.dart';
import 'package:accountee/features/platforms/data/repository/platform_local_repository.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/providers/platform_dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlatformNotifier extends AsyncNotifier<List<PlatformEntity>> {
  PlatformLocalRepository get repository =>
      ref.read(platformRepositoryProvider);

  @override
  Future<List<PlatformEntity>> build() async {
    final repository = ref.watch(platformRepositoryProvider);
    return List.unmodifiable(await repository.getPlatforms());
  }

  Future<bool> createPlatform(String name) async {
    return _mutate(
      () => repository.createPlatform(PlatformPayload(name: name)),
    );
  }

  Future<PlatformEntity?> getPlatformById({required int id}) async {
    return await repository.getPlatformById(id: id);
  }

  Future<bool> updatePlatform({required int id, required String name}) async {
    return _mutate(
      () => repository.updatePlatform(
        id: id,
        platform: PlatformPayload(name: name),
      ),
    );
  }

  Future<bool> deletePlatform({required int id}) async {
    return _mutate(() => repository.deletePlatform(id: id));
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

        return List<PlatformEntity>.unmodifiable(
          await repository.getPlatforms(),
        );
      }),
    );

    if (isDisposed) return false;
    state = result;

    return !result.hasError;
  }
}
