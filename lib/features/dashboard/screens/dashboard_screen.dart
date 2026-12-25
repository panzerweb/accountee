import 'package:accountee/core/router/app_routes.dart';
import 'package:accountee/core/styles/app_text_styles.dart';
import 'package:accountee/features/dashboard/components/account_overview_card.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Accountee", isMainScreen: true),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dashboard header
              Text("Dashboard", style: AppTextStyles.titleLarge),

              const SizedBox(height: 4),

              Text(
                "Manage and organize your accounts.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 24),

              Consumer(
                builder: (context, ref, child) {
                  final platformCount = ref.watch(platformCountProviders);
                  final accountCount = ref.watch(platformAccountCountProvider);
                  final ownerCount = ref.watch(ownerAccountCountProvider);

                  return AccountOverviewCard(
                    totalAccounts: accountCount.value ?? 0,
                    totalPlatforms: platformCount.value ?? 0,
                    totalHolders: ownerCount.value ?? 0,
                  );
                },
              ),

              const SizedBox(height: 32),

              // Quick access
              Text("Quick access", style: AppTextStyles.titleLarge),

              const SizedBox(height: 12),

              LayoutBuilder(
                builder: (context, constraints) {
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      VerticalCard(
                        icon: Icons.apps,
                        title: 'Platforms',
                        subtitle: "Your saved platforms",
                        mediaHeight: 48,
                        onTap: () {
                          context.push(AppRoutes.platforms);
                        },
                      ),
                      VerticalCard(
                        icon: Icons.people,
                        title: 'Holders',
                        subtitle: "List of account holders.",
                        mediaHeight: 48,
                        onTap: () {
                          context.push(AppRoutes.owners);
                        },
                      ),
                      VerticalCard(
                        icon: Icons.account_box,
                        title: 'Accounts',
                        subtitle: "Your saved accounts",
                        mediaHeight: 48,
                        onTap: () {
                          context.push(AppRoutes.accounts);
                        },
                      ),
                      VerticalCard(
                        icon: Icons.help,
                        title: 'Help',
                        onTap: () => context.push(AppRoutes.help),
                        subtitle: "Guides, privacy and app information.",
                        mediaHeight: 48,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
