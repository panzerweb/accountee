import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/core/utils/validators.dart';
import 'package:accountee/features/owner/data/models/owner_payload.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/custom_text_field.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OwnerFormScreen extends ConsumerStatefulWidget {
  final OwnerEntity? existingOwnerData;

  const OwnerFormScreen({super.key, this.existingOwnerData});

  @override
  ConsumerState<OwnerFormScreen> createState() => _OwnerFormScreenState();
}

class _OwnerFormScreenState extends ConsumerState<OwnerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneNumberController;
  late final TextEditingController _emailController;
  bool _isSubmitting = false;
  bool get _isEditing => widget.existingOwnerData != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingOwnerData?.name ?? '',
    );
    _phoneNumberController = TextEditingController(
      text: widget.existingOwnerData?.phoneNumber ?? '',
    );
    _emailController = TextEditingController(
      text: widget.existingOwnerData?.email ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || ref.read(ownerProvider).isLoading) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      final notifier = ref.read(ownerProvider.notifier);
      final payload = OwnerPayload(
        name: _nameController.text.trim(),
        phoneNumber: _phoneNumberController.text.trim(),
        email: _emailController.text.trim(),
      );
      final succeeded = _isEditing
          ? await notifier.updateOwner(
              id: widget.existingOwnerData!.id,
              owner: payload,
            )
          : await notifier.createOwner(payload);
      if (!mounted) return;
      if (succeeded) {
        context.pop();
      } else {
        _showSaveError(ref.read(ownerProvider).error);
      }
    } catch (error) {
      if (mounted) _showSaveError(error);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSaveError(Object? error) => GlobalSnackBar.show(
    context,
    message: error == null
        ? 'Unable to save account holder. Please try again.'
        : LocalErrorMapper.map(error).message,
    status: SnackBarStatus.error,
  );

  @override
  Widget build(BuildContext context) {
    final canSubmit = !_isSubmitting && !ref.watch(ownerProvider).isLoading;
    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing ? 'Edit Account Holder' : 'Add Account Holder',
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Keep the name and contact details for this account holder up to date.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    VerticalCard(
                      title: 'Name',
                      subtitle:
                          'Use a name you can recognize when assigning accounts.',
                      child: CustomTextField(
                        controller: _nameController,
                        label: 'Full name *',
                        hintText: 'Enter account holder name',
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.person_outline),
                        enabled: !_isSubmitting,
                        validator: Validators.required,
                      ),
                    ),
                    const SizedBox(height: 16),
                    VerticalCard(
                      title: 'Contact details',
                      subtitle:
                          'An email address is required. A phone number is optional.',
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _emailController,
                            label: 'Email address *',
                            hintText: 'name@example.com',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            prefixIcon: const Icon(Icons.email_outlined),
                            enabled: !_isSubmitting,
                            autocorrect: false,
                            validator: (value) =>
                                Validators.required(value) ??
                                Validators.email(value),
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _phoneNumberController,
                            label: 'Phone number',
                            hintText: 'Enter phone number',
                            helperText: 'Optional',
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            prefixIcon: const Icon(Icons.phone_outlined),
                            enabled: !_isSubmitting,
                            validator: Validators.phone,
                            onFieldSubmitted: (_) {
                              if (canSubmit) _submit();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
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
                        semanticsLabel: 'Saving account holder',
                      ),
                      const SizedBox(height: 8),
                    ],
                    BaseButton(
                      text: _isSubmitting
                          ? 'Saving...'
                          : (_isEditing
                                ? 'Update account holder'
                                : 'Save account holder'),
                      icon: _isSubmitting ? null : Icons.check,
                      onPressed: canSubmit ? _submit : null,
                      fullWidth: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
