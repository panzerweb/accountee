import 'package:accountee/core/config/database_provider.dart';
import 'package:accountee/features/owner/providers/owner_dependencies.dart';
import 'package:accountee/features/platformaccounts/data/datasource/platform_accounts_local_datasource.dart';
import 'package:accountee/features/platformaccounts/data/repository/platform_accounts_local_repository.dart';
import 'package:accountee/features/platformaccounts/domain/repository/platform_accounts_local_repositoryimpl.dart';
import 'package:accountee/features/platforms/providers/platform_dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final platformAccountsDataSourceProvider =
    Provider<PlatformAccountsLocalDatasource>((ref) {
      final database = ref.watch(databaseProvider);
      return PlatformAccountsLocalDatasourceImpl(database);
    });

final platformAccountsRepositoryProvider =
    Provider<PlatformAccountsLocalRepository>((ref) {
      return PlatformAccountsLocalRepositoryImpl(
        datasource: ref.watch(platformAccountsDataSourceProvider),
        platformRepository: ref.watch(platformRepositoryProvider),
        ownerRepository: ref.watch(ownerRepositoryProvider),
      );
    });
