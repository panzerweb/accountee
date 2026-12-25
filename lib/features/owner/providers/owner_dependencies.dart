import 'package:accountee/core/config/database_provider.dart';
import 'package:accountee/features/owner/data/datasource/owner_local_datasource.dart';
import 'package:accountee/features/owner/data/repository/owner_local_repository.dart';
import 'package:accountee/features/owner/domain/repository/owner_local_repositoryimpl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ownerDataSourceProvider = Provider<OwnerLocalDatasource>((ref) {
  final database = ref.watch(databaseProvider);
  return OwnerLocalDatasourceImpl(database);
});

final ownerRepositoryProvider = Provider<OwnerLocalRepository>((ref) {
  return OwnerLocalRepositoryImpl(
    datasource: ref.watch(ownerDataSourceProvider),
  );
});
