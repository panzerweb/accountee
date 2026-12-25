import 'package:accountee/core/providers/app_providers.dart';
import 'package:accountee/core/router/app_routes.dart';
import 'package:accountee/core/services/share_services.dart';
import 'package:accountee/core/utils/validators.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/platformaccounts/presentation/models/account_share_draft.dart';
import 'package:accountee/shared/widgets/custom_text_area.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

enum _ShareChannel { email, sms, any }

class NotesForm extends ConsumerStatefulWidget {
  const NotesForm({super.key, required this.draft});
  final AccountShareDraft draft;

  @override
  ConsumerState<NotesForm> createState() => _NotesFormState();
}

class _NotesFormState extends ConsumerState<NotesForm> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  bool _includePassword = false;
  bool _busy = false;
  String? _feedback;
  bool _feedbackIsError = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  OwnerEntity? _currentHolder() => ref
      .read(ownerProvider)
      .valueOrNull
      ?.where((holder) => holder.id == widget.draft.holderId)
      .firstOrNull;

  void _showFeedback(String text, {bool error = false}) {
    setState(() {
      _feedback = text;
      _feedbackIsError = error;
    });
  }

  Future<void> _share(_ShareChannel channel, {Rect? origin}) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      final service = ref.read(shareServicesProvider);
      final message = service.prepareAccountDetails(
        platformName: widget.draft.platformName,
        username: widget.draft.username ?? '',
        email: widget.draft.email ?? '',
        notes: _notesController.text,
        password: _includePassword ? widget.draft.password : null,
      );
      if (channel == _ShareChannel.any) {
        final result = await service.shareMessage(
          message,
          sharePositionOrigin: origin,
        );
        if (!mounted) return;
        if (result.status != ShareResultStatus.dismissed) {
          _showFeedback('Sharing opened.');
        }
        return;
      }
      final holder = _currentHolder();
      final result = channel == _ShareChannel.email
          ? await service.composeEmail(
              recipient: holder?.email ?? '',
              message: message,
            )
          : await service.composeSms(
              recipient: holder?.phoneNumber ?? '',
              message: message,
            );
      if (!mounted) return;
      final label = channel == _ShareChannel.email ? 'Email' : 'SMS';
      switch (result) {
        case ComposerResult.opened:
          _showFeedback('$label composer opened.');
        case ComposerResult.cancelled:
          break;
        case ComposerResult.unavailable:
          _showFeedback(
            '$label is unavailable on this device. Try Share via\u2026 instead.',
            error: true,
          );
        case ComposerResult.failed:
          _showFeedback(
            'The message could not be prepared. Please try again.',
            error: true,
          );
      }
    } catch (_) {
      if (mounted) {
        _showFeedback(
          'Unable to open sharing. Please try again or use Share via\u2026 instead.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editHolder(OwnerEntity holder) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await context.push(AppRoutes.ownerMutate, extra: holder);
      if (!mounted) return;
      final _ = await ref.refresh(ownerProvider.future);
    } catch (_) {
      if (mounted) {
        _showFeedback(
          'Unable to refresh the account holder. Please try again.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final holders = ref.watch(ownerProvider);
    final holder = holders.valueOrNull
        ?.where((holder) => holder.id == widget.draft.holderId)
        .firstOrNull;
    final service = ref.watch(shareServicesProvider);
    final email = holder?.email?.trim() ?? '';
    final phone = holder?.phoneNumber?.trim() ?? '';
    final contactsReady =
        !holders.isLoading && !holders.hasError && holder != null;
    final validEmail = email.isNotEmpty && Validators.email(email) == null;
    final validPhone = phone.isNotEmpty && Validators.phone(phone) == null;
    final scheme = Theme.of(context).colorScheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VerticalCard(
            title: widget.draft.platformName,
            subtitle:
                'Sharing uses the current form details and does not save changes.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.draft.username?.trim().isNotEmpty ?? false)
                  Text('Username: ${widget.draft.username}'),
                if (widget.draft.email?.trim().isNotEmpty ?? false)
                  Text('Login email: ${widget.draft.email}'),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include password'),
                  subtitle: const Text(
                    'Only include it when you intend to share the password. Recovery codes are excluded.',
                  ),
                  value: _includePassword,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _includePassword = value),
                ),
                const SizedBox(height: 16),
                CustomTextArea(
                  controller: _notesController,
                  label: 'Notes',
                  hintText: 'Add a message for the recipient',
                  helperText: 'Optional - Up to 255 characters - Not saved',
                  minLines: 3,
                  maxLines: 6,
                  enabled: !_busy,
                  validator: (value) => Validators.maxLength(value, 255),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          VerticalCard(
            title: 'Share with account holder',
            subtitle: contactsReady
                ? holder.name
                : 'Account holder contact details',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (holders.isLoading)
                  const LinearProgressIndicator(
                    semanticsLabel: 'Loading contact details',
                  ),
                if (holders.hasError) ...[
                  const Text(
                    'Unable to load contact details. You can still use Share via\u2026',
                  ),
                  const SizedBox(height: 8),
                  OutlineButton(
                    text: 'Retry contacts',
                    onPressed: _busy
                        ? null
                        : () => ref.invalidate(ownerProvider),
                  ),
                ] else if (!holders.isLoading && holder == null)
                  const Text(
                    'This account holder is no longer available. You can still use Share via\u2026',
                  ),
                const SizedBox(height: 12),
                Text(
                  validEmail
                      ? 'To: $email'
                      : email.isEmpty
                      ? 'No email address saved.'
                      : 'The saved email address is invalid.',
                ),
                const SizedBox(height: 8),
                OutlineButton(
                  text: 'Email account holder',
                  icon: Icons.email_outlined,
                  fullWidth: true,
                  onPressed: !_busy && contactsReady && validEmail
                      ? () => _share(_ShareChannel.email)
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  validPhone
                      ? 'To: $phone'
                      : phone.isEmpty
                      ? 'No phone number saved.'
                      : 'The saved phone number is invalid.',
                ),
                if (!service.supportsSms)
                  const Text(
                    'SMS composition is available on Android and iOS.',
                  ),
                const SizedBox(height: 8),
                OutlineButton(
                  text: 'SMS account holder',
                  icon: Icons.sms_outlined,
                  fullWidth: true,
                  onPressed:
                      !_busy &&
                          contactsReady &&
                          validPhone &&
                          service.supportsSms
                      ? () => _share(_ShareChannel.sms)
                      : null,
                ),
                if (holder != null) ...[
                  const SizedBox(height: 16),
                  OutlineButton(
                    text: 'Edit account holder',
                    icon: Icons.person_outline,
                    fullWidth: true,
                    onPressed: _busy || !contactsReady
                        ? null
                        : () => _editHolder(holder),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          VerticalCard(
            title: 'Choose another destination',
            subtitle:
                'Select any supported app and recipient using your device\u2019s share sheet.',
            footer: Builder(
              builder: (buttonContext) => BaseButton(
                text: 'Share via\u2026',
                icon: Icons.share_outlined,
                fullWidth: true,
                onPressed: _busy
                    ? null
                    : () {
                        final box =
                            buttonContext.findRenderObject() as RenderBox?;
                        final origin = box == null
                            ? null
                            : box.localToGlobal(Offset.zero) & box.size;
                        _share(_ShareChannel.any, origin: origin);
                      },
              ),
            ),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(semanticsLabel: 'Opening sharing'),
          ],
          if (_feedback != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: GlobalListTile(
                title: _feedback!,
                icon: _feedbackIsError
                    ? Icons.error_outline
                    : Icons.info_outline,
                backgroundColor: _feedbackIsError
                    ? scheme.errorContainer
                    : scheme.secondaryContainer,
                foregroundColor: _feedbackIsError
                    ? scheme.onErrorContainer
                    : scheme.onSecondaryContainer,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Review the recipient and message in the other app before sending. Opening an app does not confirm delivery.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
