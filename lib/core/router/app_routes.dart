/*

Developers can then navigate using:
  context.go(AppRoutes.home);


Or through named routes:
  context.goNamed(AppRoutes.homeName);


Required package:
  flutter pub add go_router

*/

import 'package:accountee/features/dashboard/screens/dashboard_screen.dart';
import 'package:accountee/features/help/presentation/screens/help_screen.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/screens/owner_form_screen.dart';
import 'package:accountee/features/owner/presentation/screens/owners_screen.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/screens/account_form_screen.dart';
import 'package:accountee/features/platformaccounts/presentation/screens/accounts_screen.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/screens/platform_form_screen.dart';
import 'package:accountee/features/platforms/presentation/screens/platform_screens.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  AppRoutes._();

  // Route paths
  static const String home = '/';
  static const String help = '/help';
  static const String platforms = '/platforms';
  static const String platformMutate = '/mutate-platform';
  static const String owners = '/owners';
  static const String ownerMutate = '/mutate-owner';
  static const String accounts = '/accounts';
  static const String accountMutate = '/mutate-account';

  // Route names
  static const String homeName = 'home';
  static const String helpName = 'help';
  static const String platformsName = 'platforms';
  static const String platformsMutateName = 'platforms-mutate';
  static const String ownersName = 'owners';
  static const String ownersMutateName = 'owners-mutate';
  static const String accountsName = 'accounts';
  static const String accountMutateName = 'accounts-mutate';

  static final GoRouter router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(
        path: home,
        name: homeName,
        builder: (context, state) {
          return DashboardScreen();
        },
      ),

      GoRoute(
        path: help,
        name: helpName,
        builder: (context, state) => const HelpScreen(),
      ),

      // Register additional routes here.
      // Platforms
      GoRoute(
        path: platforms,
        name: platformsName,
        builder: (context, state) {
          return PlatformScreens();
        },
      ),
      GoRoute(
        path: platformMutate,
        name: platformsMutateName,
        builder: (context, state) {
          final existingPlatform = state.extra as PlatformEntity?;

          return PlatformFormScreen(existingPlatform: existingPlatform);
        },
      ),

      // Owners
      GoRoute(
        path: owners,
        name: ownersName,
        builder: (context, state) {
          return OwnersScreen();
        },
      ),

      GoRoute(
        path: ownerMutate,
        name: ownersMutateName,
        builder: (context, state) {
          final existingOwner = state.extra as OwnerEntity?;

          return OwnerFormScreen(existingOwnerData: existingOwner);
        },
      ),

      // Platform Accounts
      GoRoute(
        path: accounts,
        name: accountsName,
        builder: (context, state) {
          return AccountsScreen();
        },
      ),

      GoRoute(
        path: accountMutate,
        name: accountMutateName,
        builder: (context, state) {
          return AccountFormScreen(
            existingAccountData: state.extra as PlatformAccountEntity?,
          );
        },
      ),
    ],

    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found'))),
  );
}
