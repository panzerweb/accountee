import 'package:accountee/core/providers/app_providers.dart';
import 'package:accountee/shared/layout/custom_app_bar.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageInfo = ref.watch(appPackageInfoProvider);
    final info = packageInfo.asData?.value;
    final version = packageInfo.when(
      data: (info) => 'Version ${info.version} (build ${info.buildNumber})',
      loading: () => 'Loading version\u2026',
      error: (_, _) => 'Version unavailable',
    );
    return Scaffold(
      appBar: const CustomAppBar(title: 'Help & About'),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'A little guidance for your accounts',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Learn how Accountee organizes accounts, shares details, and handles your data.',
                  ),
                  const SizedBox(height: 24),
                  const VerticalCard(
                    title: 'Getting started',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Detail(
                          title: '1. Add a platform',
                          body:
                              'Create the service or app where an account is registered, such as Google or GitHub.',
                        ),
                        _Detail(
                          title: '2. Add an account holder',
                          body:
                              'Save the person\u2019s name and contact details. Their contact email is where you can send details; it can differ from the email used to sign in.',
                        ),
                        _Detail(
                          title: '3. Save an account',
                          body:
                              'Choose a platform and holder, enter the password, and add a username, login email, or recovery codes as needed.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const VerticalCard(
                    title: 'Managing accounts',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Detail(
                          title: 'Find and update',
                          body:
                              'Use search on Accounts, Account Holders, or Platforms. Tap a list item to edit it, and pull down from the top of a list to refresh.',
                        ),
                        _Detail(
                          title: 'Delete a record',
                          body:
                              'Swipe a list item to the left and confirm deletion. There is no in-app undo. Remove linked accounts before deleting their platform or holder.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const VerticalCard(
                    title: 'Sharing details',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Detail(
                          title: 'Start from the account form',
                          body:
                              'Complete the required fields and tap Share account details. Sharing uses the current form values, including unsaved edits. It does not save your changes.',
                        ),
                        _Detail(
                          title: 'Choose what to include',
                          body:
                              'Add optional notes of up to 255 characters. Include password starts off each time you open sharing. Recovery codes are never included, and notes are not saved.',
                        ),
                        _Detail(
                          title: 'Choose a destination',
                          body:
                              'Email account holder and SMS account holder open a draft addressed to the holder\u2019s saved contact details. Share via\u2026 lets you choose another app and recipient. Edit the holder if a contact detail is missing or invalid.',
                        ),
                        _Detail(
                          title: 'Review and send',
                          body:
                              'Check the recipient and contents in the other app, then send or cancel there. Opening a composer or choosing a share-sheet action does not confirm delivery. SMS availability and messaging charges depend on your device and provider.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const VerticalCard(
                    title: 'Privacy & data',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Detail(
                          title: 'Stored on your device',
                          body:
                              'Platforms, account holder names and contacts, login details, passwords, and recovery codes are stored in a local database. This version does not provide cloud synchronization or in-app backup and restore.',
                        ),
                        _Detail(
                          title: 'Credential protection',
                          body:
                              'This version does not add application-level encryption to stored passwords or recovery codes. Keep access to your device protected.',
                        ),
                        _Detail(
                          title: 'When information leaves Accountee',
                          body:
                              'When you choose email, SMS, or Share via\u2026, the prepared message is passed to another application. That app and your messaging provider handle it according to their own settings and policies. Shared copies cannot be recalled by deleting the original in Accountee.',
                        ),
                        _Detail(
                          title: 'Notes, deletion, and recovery',
                          body:
                              'Accountee keeps sharing notes only while the sharing form is open; copies passed to another app are managed there. Delete saved records from their lists. Accountee does not offer recovery for deleted records or lost app data. Device or operating-system backups may behave separately; recovery is not guaranteed.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const VerticalCard(
                    title: 'Common questions',
                    child: Column(
                      children: [
                        _Question(
                          question:
                              'Why can\u2019t I delete a holder or platform?',
                          answer:
                              'A saved account still references that record. Delete the linked accounts first, or edit them to use another holder or platform.',
                        ),
                        _Question(
                          question:
                              'Why is an email or SMS option unavailable?',
                          answer:
                              'Check that the holder has a valid email address or phone number. Email needs an email application; SMS needs a supported Android or iOS device configured for messaging. You can still try Share via\u2026',
                        ),
                        _Question(
                          question:
                              'Why did sharing use different details from the saved account?',
                          answer:
                              'Sharing uses what is currently entered in the account form. Save separately if you want those changes stored in Accountee.',
                        ),
                        _Question(
                          question: 'Did my message arrive?',
                          answer:
                              'Accountee does not track delivery. Check the email or messaging application for its send status and delivery information.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  VerticalCard(
                    title: 'About Accountee',
                    subtitle:
                        'Organize platforms, account holders, and account details in one place.',
                    footer: OutlineButton(
                      text: 'Open-source licenses',
                      icon: Icons.description_outlined,
                      fullWidth: true,
                      onPressed: () => showLicensePage(
                        context: context,
                        applicationName: 'Accountee',
                        applicationVersion: info == null
                            ? null
                            : '${info.version}+${info.buildNumber}',
                      ),
                    ),
                    child: Text(version),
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

class _Detail extends StatelessWidget {
  const _Detail({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(body, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}

class _Question extends StatelessWidget {
  const _Question({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: 16),
    expandedAlignment: Alignment.centerLeft,
    title: Text(question),
    children: [Text(answer)],
  );
}
