import 'package:accountee/core/router/app_routes.dart';
import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OwnersScreen extends ConsumerStatefulWidget {
  const OwnersScreen({super.key});

  @override
  ConsumerState<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends ConsumerState<OwnersScreen> {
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
      final _ = await ref.refresh(ownerProvider.future);
    } catch (_) {
      // The provider exposes the failure in the retry state below.
    }
  }

  Future<bool> _delete(OwnerEntity item) async {
    final confirmed = await GlobalConfirmDialog.show(
      context,
      title: 'Delete account holder?',
      message: 'Delete ${item.name}? This cannot be undone.',
      confirmText: 'Delete',
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !mounted) return false;

    try {
      final succeeded = await ref
          .read(ownerProvider.notifier)
          .deleteOwner(id: item.id);
      if (!mounted) return false;
      GlobalSnackBar.show(
        context,
        message: succeeded
            ? 'Account holder deleted.'
            : LocalErrorMapper.map(
                ref.read(ownerProvider).error ??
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
    final asyncItems = ref.watch(ownerProvider);
    final items = asyncItems.valueOrNull ?? <OwnerEntity>[];
    final recordLabel = items.length == 1
        ? 'account holder'
        : 'account holders';
    final matching = items
        .where(
          (item) => [
            item.name,
            item.email,
            item.phoneNumber,
          ].any((value) => value?.toLowerCase().contains(_query) ?? false),
        )
        .toList();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Account Holders'),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add account holder',
        onPressed: () => context.push(AppRoutes.ownerMutate),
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
                            'Saved account holders',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'The people behind your accounts, all in one place.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          GlobalSearchBar(
                            controller: _searchController,
                            hintText: 'Search name, email or phone',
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
                            title: 'Unable to load account holders',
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
                                    ? Icons.people_outline
                                    : Icons.search_off,
                                title: items.isEmpty
                                    ? 'No account holders yet'
                                    : 'No matching account holders',
                                message: items.isEmpty
                                    ? 'Add your first account holder to get started.'
                                    : 'Try a different search or clear your search.',
                                action: items.isEmpty
                                    ? 'Add account holder'
                                    : 'Clear search',
                                onPressed: items.isEmpty
                                    ? () => context.push(AppRoutes.ownerMutate)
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
                                  title: item.name,
                                  subtitle: [
                                    if (item.email?.trim().isNotEmpty ?? false)
                                      'Email: ${item.email}',
                                    if (item.phoneNumber?.trim().isNotEmpty ??
                                        false)
                                      'Phone: ${item.phoneNumber}',
                                    if (!(item.email?.trim().isNotEmpty ??
                                            false) &&
                                        !(item.phoneNumber?.trim().isNotEmpty ??
                                            false))
                                      'No contact details',
                                  ].join('\n'),
                                  subtitleColor: scheme.onSurfaceVariant,
                                  leading: CircleAvatar(
                                    backgroundColor: scheme.primaryContainer,
                                    foregroundColor: scheme.onPrimaryContainer,
                                    child: const Icon(Icons.people_outline),
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  borderColor: scheme.outlineVariant,
                                  onTap: () => context.push(
                                    AppRoutes.ownerMutate,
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
