import 'dart:async';

import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/data/mapper/owner_dto_mapper.dart';
import 'package:accountee/features/owner/data/models/owner_payload.dart';
import 'package:accountee/features/owner/data/repository/owner_local_repository.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/providers/owner_dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OwnerNotifier extends AsyncNotifier<List<OwnerEntity>> {
  OwnerLocalRepository get repository => ref.read(ownerRepositoryProvider);

  @override
  Future<List<OwnerEntity>> build() async {
    final repository = ref.watch(ownerRepositoryProvider);
    return List.unmodifiable(await repository.getOwners());
  }

  Future<bool> createOwner(OwnerPayload owner) async {
    return _mutate(() => repository.createOwner(owner));
  }

  Future<OwnerEntity?> getOwnerById({required int id}) async {
    return repository.getOwnerById(id: id);
  }

  Future<bool> updateOwner({
    required int id,
    required OwnerPayload owner,
  }) async {
    return _mutate(() => repository.updateOwner(id: id, owner: owner));
  }

  Future<bool> deleteOwner({required int id}) async {
    return _mutate(() => repository.deleteOwner(id: id));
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
        return List<OwnerEntity>.unmodifiable(await repository.getOwners());
      }),
    );

    if (isDisposed) return false;
    state = result;
    return !result.hasError;
  }
}
