import 'package:accountee/core/config/database_provider.dart';
import 'package:accountee/features/platforms/data/datasource/platform_local_datasource.dart';
import 'package:accountee/features/platforms/data/repository/platform_local_repository.dart';
import 'package:accountee/features/platforms/domain/repository/platform_local_repositoryimpl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final platformDataSourceProvider = Provider<PlatformLocalDatasource>((ref) {
  final database = ref.watch(databaseProvider);

  return PlatformLocalDatasourceImpl(database);
});

final platformRepositoryProvider = Provider<PlatformLocalRepository>((ref) {
  return PlatformLocalRepositoryimpl(
    datasource: ref.watch(platformDataSourceProvider),
  );
});
