import 'package:flutter/material.dart';

class AccountOverviewCard extends StatelessWidget {
  final int totalAccounts;
  final int totalPlatforms;
  final int totalHolders;

  const AccountOverviewCard({
    super.key,
    required this.totalAccounts,
    required this.totalPlatforms,
    required this.totalHolders,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: colors.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                "Account overview",
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            totalAccounts.toString(),
            style: theme.textTheme.displaySmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            "Total saved accounts",
            style: TextStyle(color: colors.onPrimaryContainer),
          ),

          const SizedBox(height: 16),

          Divider(color: colors.onPrimaryContainer.withValues(alpha: 0.15)),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _StatItem(label: "Platforms", value: totalPlatforms),
              ),
              Expanded(
                child: _StatItem(label: "Account holders", value: totalHolders),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value.toString(),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: color)),
      ],
    );
  }
}
