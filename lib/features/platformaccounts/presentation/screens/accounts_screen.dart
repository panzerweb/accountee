import 'package:accountee/core/router/app_routes.dart';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _refresh() async {
    try {
      final _ = await ref.refresh(platformAccountsProvider.future);
    } catch (_) {
      // The provider exposes the failure in the retry state below.
    }
  }

  Future<bool> _delete(PlatformAccountEntity item) async {
    final confirmed = await GlobalConfirmDialog.show(
      context,
      title: 'Delete account?',
      message:
          'Delete the ${item.platform.name} account for ${item.owner.name}? This cannot be undone.',
      confirmText: 'Delete',
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !mounted) return false;

    try {
      final succeeded = await ref
          .read(platformAccountsProvider.notifier)
          .deletePlatformAccount(id: item.id);
      if (!mounted) return false;
      GlobalSnackBar.show(
        context,
        message: succeeded
            ? 'Account deleted.'
            : LocalErrorMapper.map(
                ref.read(platformAccountsProvider).error ??
                    StateError('Deletion was not completed'),
              ).message,
        status: succeeded ? SnackBarStatus.success : SnackBarStatus.error,
      );
    } catch (error) {
      if (mounted) {
        GlobalSnackBar.show(
          context,
          message: LocalErrorMapper.map(error).message,
          status: SnackBarStatus.error,
        );
      }
    }
    // Provider reloads own row removal; never dismiss a second time locally.
    return false;
  }

  Widget _stateCard({
    required IconData icon,
    required String title,
    required String message,
    required String action,
    required VoidCallback onPressed,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: VerticalCard(
        title: title,
        subtitle: message,
        media: Icon(
          icon,
          size: 40,
          color: Theme.of(context).colorScheme.primary,
        ),
        mediaHeight: 72,
        footer: OutlineButton(
          text: action,
          onPressed: onPressed,
          fullWidth: true,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final asyncItems = ref.watch(platformAccountsProvider);
    final items = asyncItems.valueOrNull ?? <PlatformAccountEntity>[];
    final recordLabel = items.length == 1 ? 'account' : 'accounts';
    final matching = items
        .where(
          (item) => [
            item.platform.name,
            item.owner.name,
            item.username,
            item.email,
          ].any((value) => value?.toLowerCase().contains(_query) ?? false),
        )
        .toList();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Accounts'),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add account',
        onPressed: () => context.push(AppRoutes.accountMutate),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saved accounts',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Keep your saved sign-ins organized and easy to find.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          GlobalSearchBar(
                            controller: _searchController,
                            hintText:
                                'Search platform, holder, username or email',
                            onSearch: (value) => setState(
                              () => _query = value.trim().toLowerCase(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (asyncItems.hasValue && !asyncItems.isLoading)
                            Text(
                              _query.isEmpty
                                  ? '${items.length} $recordLabel'
                                  : '${matching.length} of ${items.length} $recordLabel',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  ...asyncItems.when(
                    loading: () => [
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ],
                    error: (error, _) => [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        sliver: SliverFillRemaining(
                          hasScrollBody: false,
                          child: _stateCard(
                            icon: Icons.cloud_off_outlined,
                            title: 'Unable to load accounts',
                            message: LocalErrorMapper.map(error).message,
                            action: 'Try again',
                            onPressed: _refresh,
                          ),
                        ),
                      ),
                    ],
                    data: (_) {
                      if (items.isEmpty || matching.isEmpty) {
                        return [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                            sliver: SliverFillRemaining(
                              hasScrollBody: false,
                              child: _stateCard(
                                icon: items.isEmpty
                                    ? Icons.account_box_outlined
                                    : Icons.search_off,
                                title: items.isEmpty
                                    ? 'No accounts yet'
                                    : 'No matching accounts',
                                message: items.isEmpty
                                    ? 'Add your first account to get started.'
                                    : 'Try a different search or clear your search.',
                                action: items.isEmpty
                                    ? 'Add account'
                                    : 'Clear search',
                                onPressed: items.isEmpty
                                    ? () =>
                                          context.push(AppRoutes.accountMutate)
                                    : _clearSearch,
                              ),
                            ),
                          ),
                        ];
                      }
                      return [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                          sliver: SliverList.separated(
                            itemCount: matching.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = matching[index];
                              return Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) => _delete(item),
                                background: Container(
                                  decoration: BoxDecoration(
                                    color: scheme.errorContainer,
                                    borderRadius: ComponentStyles.rounded(),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: scheme.onErrorContainer,
                                  ),
                                ),
                                child: GlobalListTile(
                                  title: item.platform.name,
                                  subtitle: [
                                    'Holder: ${item.owner.name}',
                                    if (item.username?.trim().isNotEmpty ??
                                        false)
                                      'Username: ${item.username}',
                                    if (item.email?.trim().isNotEmpty ?? false)
                                      'Email: ${item.email}',
                                  ].join('\n'),
                                  subtitleColor: scheme.onSurfaceVariant,
                                  leading: CircleAvatar(
                                    backgroundColor: scheme.primaryContainer,
                                    foregroundColor: scheme.onPrimaryContainer,
                                    child: const Icon(
                                      Icons.account_box_outlined,
                                    ),
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  borderColor: scheme.outlineVariant,
                                  onTap: () => context.push(
                                    AppRoutes.accountMutate,
                                    extra: item,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
