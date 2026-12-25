import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/core/utils/validators.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/custom_text_field.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PlatformFormScreen extends ConsumerStatefulWidget {
  final PlatformEntity? existingPlatform;

  const PlatformFormScreen({super.key, this.existingPlatform});

  @override
  ConsumerState<PlatformFormScreen> createState() => _PlatformFormScreenState();
}

class _PlatformFormScreenState extends ConsumerState<PlatformFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSubmitting = false;
  bool get _isEditing => widget.existingPlatform != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingPlatform?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || ref.read(platformProvider).isLoading) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      final notifier = ref.read(platformProvider.notifier);
      final succeeded = _isEditing
          ? await notifier.updatePlatform(
              id: widget.existingPlatform!.id,
              name: _nameController.text.trim(),
            )
          : await notifier.createPlatform(_nameController.text.trim());
      if (!mounted) return;
      if (succeeded) {
        context.pop();
      } else {
        _showSaveError(ref.read(platformProvider).error);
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
        ? 'Unable to save platform. Please try again.'
        : LocalErrorMapper.map(error).message,
    status: SnackBarStatus.error,
  );

  @override
  Widget build(BuildContext context) {
    final canSubmit = !_isSubmitting && !ref.watch(platformProvider).isLoading;
    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing ? 'Edit Platform' : 'Add Platform',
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
                      'Give this service a recognizable name to find it easily when adding accounts.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    VerticalCard(
                      title: 'Platform details',
                      subtitle:
                          'The service or app where your accounts are registered.',
                      child: CustomTextField(
                        controller: _nameController,
                        label: 'Platform name *',
                        hintText: 'For example, Google or GitHub',
                        prefixIcon: const Icon(Icons.apps_outlined),
                        textInputAction: TextInputAction.done,
                        enabled: !_isSubmitting,
                        validator: Validators.required,
                        onFieldSubmitted: (_) {
                          if (canSubmit) _submit();
                        },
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
                        semanticsLabel: 'Saving platform',
                      ),
                      const SizedBox(height: 8),
                    ],
                    BaseButton(
                      text: _isSubmitting
                          ? 'Saving...'
                          : (_isEditing ? 'Update platform' : 'Save platform'),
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
