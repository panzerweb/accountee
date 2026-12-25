import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/features/platformaccounts/presentation/models/account_share_draft.dart';
import 'package:accountee/features/platformaccounts/presentation/widgets/notes_form.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/custom_bottom_dialog.dart';
import 'package:accountee/shared/widgets/custom_password_field.dart';
import 'package:accountee/shared/widgets/custom_text_area.dart';
import 'package:accountee/shared/widgets/custom_text_field.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  final PlatformAccountEntity? existingAccountData;

  const AccountFormScreen({super.key, this.existingAccountData});

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _platformCodesController = TextEditingController();

  int? _selectedPlatformId;
  int? _selectedOwnerId;

  bool _isSubmitting = false;
  bool _isSharingOpen = false;

  bool get _isEditing => widget.existingAccountData != null;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    final account = widget.existingAccountData;

    if (account == null) return;

    _selectedPlatformId = account.platform.id;
    _selectedOwnerId = account.owner.id;

    _usernameController.text = account.username ?? '';
    _emailController.text = account.email ?? '';
    _passwordController.text = account.password;
    _platformCodesController.text = account.platformCodes ?? '';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _platformCodesController.dispose();

    super.dispose();
  }

  String? _optionalValue(TextEditingController controller) {
    final value = controller.text.trim();

    return value.isEmpty ? null : value;
  }

  Future<void> _submit({
    required List<PlatformEntity> platforms,
    required List<OwnerEntity> owners,
  }) async {
    if (_isSubmitting || ref.read(platformAccountsProvider).isLoading) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final platformIndex = platforms.indexWhere(
      (platform) => platform.id == _selectedPlatformId,
    );

    final ownerIndex = owners.indexWhere(
      (owner) => owner.id == _selectedOwnerId,
    );

    if (platformIndex == -1 || ownerIndex == -1) {
      GlobalSnackBar.show(
        context,
        message: 'Please select a valid platform and account holder.',
        status: SnackBarStatus.error,
      );

      return;
    }

    final payload = AccountPayload(
      platform: platforms[platformIndex],
      owner: owners[ownerIndex],
      username: _optionalValue(_usernameController),
      email: _optionalValue(_emailController),
      password: _passwordController.text,
      platformCodes: _platformCodesController.text.trim().isEmpty
          ? null
          : _platformCodesController.text,
    );

    setState(() => _isSubmitting = true);

    try {
      final notifier = ref.read(platformAccountsProvider.notifier);

      final succeeded = _isEditing
          ? await notifier.updatePlatformAccount(
              id: widget.existingAccountData!.id,
              platformAccount: payload,
            )
          : await notifier.createAccount(payload);

      if (!mounted) return;
      if (succeeded) {
        context.pop();
      } else {
        _showSaveError(ref.read(platformAccountsProvider).error);
      }
    } catch (error) {
      if (mounted) _showSaveError(error);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showSaveError(Object? error) => GlobalSnackBar.show(
    context,
    message: error == null
        ? 'Unable to save account. Please try again.'
        : LocalErrorMapper.map(error).message,
    status: SnackBarStatus.error,
  );

  Future<void> _openSharing({
    required List<PlatformEntity> platforms,
    required List<OwnerEntity> owners,
  }) async {
    if (_isSubmitting ||
        _isSharingOpen ||
        ref.read(platformAccountsProvider).isLoading) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final platform = platforms
        .where((item) => item.id == _selectedPlatformId)
        .firstOrNull;
    final holder = owners
        .where((item) => item.id == _selectedOwnerId)
        .firstOrNull;
    if (platform == null || holder == null) return;
    final draft = AccountShareDraft(
      platformName: platform.name,
      holderId: holder.id,
      username: _optionalValue(_usernameController),
      email: _optionalValue(_emailController),
      password: _passwordController.text,
    );
    setState(() => _isSharingOpen = true);
    try {
      await CustomBottomDialog.show<void>(
        context: context,
        title: 'Share account details',
        maxHeightFactor: 0.95,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => NotesForm(draft: draft),
      );
    } finally {
      if (mounted) setState(() => _isSharingOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final platformsAsync = ref.watch(platformProvider);
    final ownersAsync = ref.watch(ownerProvider);
    final accountsAsync = ref.watch(platformAccountsProvider);
    final platforms = platformsAsync.asData?.value;
    final owners = ownersAsync.asData?.value;
    final canSubmit =
        platforms != null &&
        owners != null &&
        platforms.isNotEmpty &&
        owners.isNotEmpty &&
        !platformsAsync.isLoading &&
        !ownersAsync.isLoading &&
        !platformsAsync.hasError &&
        !ownersAsync.hasError &&
        !accountsAsync.isLoading &&
        !_isSubmitting;

    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing ? 'Edit Account' : 'Add Account',
        actions: [
          CustomIconButton(
            icon: Icons.share,
            onPressed: canSubmit && !_isSharingOpen
                ? () => _openSharing(platforms: platforms, owners: owners)
                : null,
            tooltip: "Share account details",
            backgroundColor: Colors.transparent,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _buildBody(
              platformsAsync: platformsAsync,
              ownersAsync: ownersAsync,
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(
        onPressed: canSubmit
            ? () => _submit(platforms: platforms, owners: owners)
            : null,
      ),
    );
  }

  Widget _buildBody({
    required AsyncValue<List<PlatformEntity>> platformsAsync,
    required AsyncValue<List<OwnerEntity>> ownersAsync,
  }) {
    if (platformsAsync.hasError || ownersAsync.hasError) {
      return _buildNotice(
        icon: Icons.cloud_off_outlined,
        title: 'Unable to load account information',
        message:
            'Platforms or account holders could not be loaded. Please try again.',
        action: 'Try again',
        onPressed: () {
          ref.invalidate(platformProvider);
          ref.invalidate(ownerProvider);
        },
      );
    }
    final platforms = platformsAsync.asData?.value;
    final owners = ownersAsync.asData?.value;
    if (platforms == null || owners == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (platforms.isEmpty || owners.isEmpty) {
      final missing = [
        if (platforms.isEmpty) 'a platform',
        if (owners.isEmpty) 'an account holder',
      ].join(' and ');
      return _buildNotice(
        icon: Icons.playlist_add_outlined,
        title: 'Missing account requirements',
        message: 'Create $missing before adding an account.',
        action: 'Go back',
        onPressed: () => context.pop(),
      );
    }
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose a platform and account holder, then add the sign-in details.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            _buildAccountInformation(platforms: platforms, owners: owners),
            const SizedBox(height: 16),
            _buildCredentials(),
            const SizedBox(height: 16),
            _buildRecoveryCodes(),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInformation({
    required List<PlatformEntity> platforms,
    required List<OwnerEntity> owners,
  }) => _FormSection(
    title: 'Account information',
    icon: Icons.layers_outlined,
    children: [
      FormField<int>(
        initialValue: _selectedPlatformId,
        validator: (value) => platforms.any((item) => item.id == value)
            ? null
            : 'Please select a platform',
        builder: (field) => GlobalDropdown<int>(
          items: platforms.map((item) => item.id).toList(),
          value: field.value,
          itemLabel: (id) => platforms.firstWhere((item) => item.id == id).name,
          label: 'Platform *',
          hint: 'Select a platform',
          enabled: !_isSubmitting,
          errorText: field.errorText,
          onChanged: (value) {
            field.didChange(value);
            setState(() => _selectedPlatformId = value);
          },
        ),
      ),
      const SizedBox(height: 16),
      FormField<int>(
        initialValue: _selectedOwnerId,
        validator: (value) => owners.any((item) => item.id == value)
            ? null
            : 'Please select an account holder',
        builder: (field) => GlobalDropdown<int>(
          items: owners.map((item) => item.id).toList(),
          value: field.value,
          itemLabel: (id) => owners.firstWhere((item) => item.id == id).name,
          label: 'Account holder *',
          hint: 'Select an account holder',
          enabled: !_isSubmitting,
          errorText: field.errorText,
          onChanged: (value) {
            field.didChange(value);
            setState(() => _selectedOwnerId = value);
          },
        ),
      ),
    ],
  );

  Widget _buildCredentials() => _FormSection(
    title: 'Credentials',
    icon: Icons.lock_outline,
    children: [
      CustomTextField(
        controller: _usernameController,
        label: 'Username',
        hintText: 'Enter username',
        helperText: 'Optional',
        prefixIcon: const Icon(Icons.alternate_email),
        textInputAction: TextInputAction.next,
        enabled: !_isSubmitting,
        autocorrect: false,
        enableSuggestions: false,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _emailController,
        label: 'Email address',
        hintText: 'name@example.com',
        helperText: 'Optional',
        prefixIcon: const Icon(Icons.email_outlined),
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        enabled: !_isSubmitting,
        autocorrect: false,
        enableSuggestions: false,
      ),
      const SizedBox(height: 16),
      CustomPasswordField(
        controller: _passwordController,
        label: 'Password *',
        hintText: 'Enter password',
        enabled: !_isSubmitting,
        textInputAction: TextInputAction.next,
        autofillHints: const [],
        validator: (value) =>
            value == null || value.isEmpty ? 'Password is required' : null,
      ),
    ],
  );

  Widget _buildRecoveryCodes() => _FormSection(
    title: 'Recovery codes',
    icon: Icons.shield_outlined,
    children: [
      CustomTextArea(
        controller: _platformCodesController,
        label: 'Platform codes',
        hintText: 'Enter backup or recovery codes',
        helperText: 'Optional',
        minLines: 4,
        maxLines: 8,
        enabled: !_isSubmitting,
      ),
    ],
  );

  Widget _buildNotice({
    required IconData icon,
    required String title,
    required String message,
    required String action,
    required VoidCallback onPressed,
  }) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: VerticalCard(
      title: title,
      subtitle: message,
      media: Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
      mediaHeight: 72,
      footer: OutlineButton(
        text: action,
        onPressed: onPressed,
        fullWidth: true,
      ),
    ),
  );

  Widget _buildBottomBar({required VoidCallback? onPressed}) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isSubmitting) ...[
                  const LinearProgressIndicator(
                    semanticsLabel: 'Saving account',
                  ),
                  const SizedBox(height: 8),
                ],
                BaseButton(
                  text: _isSubmitting
                      ? 'Saving...'
                      : (_isEditing ? 'Update account' : 'Save account'),
                  icon: _isSubmitting ? null : Icons.check,
                  onPressed: onPressed,
                  fullWidth: true,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => VerticalCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    ),
  );
}
