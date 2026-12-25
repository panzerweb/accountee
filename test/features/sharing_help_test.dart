import 'dart:async';

import 'package:accountee/core/providers/app_providers.dart';
import 'package:accountee/core/router/app_routes.dart';
import 'package:accountee/core/services/share_services.dart';
import 'package:accountee/core/styles/app_theme.dart';
import 'package:accountee/features/dashboard/screens/dashboard_screen.dart';
import 'package:accountee/features/help/presentation/screens/help_screen.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_notifier.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/models/account_share_draft.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_notifier.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/features/platformaccounts/presentation/screens/account_form_screen.dart';
import 'package:accountee/features/platformaccounts/presentation/widgets/notes_form.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_notifier.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/shared/widgets/custom_bottom_dialog.dart';
import 'package:accountee/shared/widgets/custom_text_field.dart';
import 'package:accountee/shared/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

const _date = '2026-12-25T10:00:00';
const _platform = PlatformEntity(
  id: 1,
  name: 'GitHub',
  createdAt: _date,
  updatedAt: _date,
);
final _holder = _makeHolder();
OwnerEntity _makeHolder({
  int id = 1,
  String? email = 'holder@example.com',
  String? phone = '+639171234567',
}) => OwnerEntity(
  id: id,
  name: 'Holder $id',
  email: email,
  phoneNumber: phone,
  createdAt: _date,
  updatedAt: _date,
);
const _draft = AccountShareDraft(
  platformName: 'GitHub',
  holderId: 1,
  username: 'draft-user',
  email: 'login@example.com',
  password: '  secret password  ',
);
final _account = PlatformAccountEntity(
  id: 1,
  platform: _platform,
  owner: _holder,
  username: 'saved-user',
  email: 'saved@example.com',
  password: 'saved-password',
  platformCodes: 'never-share-recovery',
  createdAt: _date,
  updatedAt: _date,
);

void main() {
  testWidgets('Help dashboard card opens the route and licenses', (
    tester,
  ) async {
    final fixture = _Fixture();
    await _mount(tester, fixture, const DashboardScreen());
    await _tap(tester, 'Help');
    expect(find.byType(HelpScreen), findsOneWidget);
    for (final title in [
      'Getting started',
      'Managing accounts',
      'Sharing details',
      'Privacy & data',
      'About Accountee',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('Version 2.3.4 (build 56)'), findsOneWidget);
    expect(
      find.textContaining('does not add application-level encryption'),
      findsOneWidget,
    );
    await _tap(tester, 'Did my message arrive?');
    expect(find.textContaining('does not track delivery'), findsOneWidget);
    await _tap(tester, 'Open-source licenses');
    expect(find.byType(LicensePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Help version loading and failure do not hide the guide', (
    tester,
  ) async {
    final fixture = _Fixture();
    fixture.versionGate = Completer<PackageInfo>();
    await _mount(tester, fixture, const HelpScreen(), settle: false);
    expect(find.text('Loading version\u2026'), findsOneWidget);
    expect(find.text('Getting started'), findsOneWidget);
    fixture.versionGate!.completeError(StateError('Metadata failed'));
    await tester.pumpAndSettle();
    expect(find.text('Version unavailable'), findsOneWidget);
    expect(find.text('Privacy & data'), findsOneWidget);
  });

  for (final editing in [false, true]) {
    testWidgets(
      'sharing ${editing ? 'edited' : 'new'} account uses validated draft without saving',
      (tester) async {
        final fixture = _Fixture();
        await _mount(
          tester,
          fixture,
          AccountFormScreen(existingAccountData: editing ? _account : null),
        );
        if (!editing) {
          await tester.tap(find.byTooltip('Share account details'));
          await tester.pumpAndSettle();
          expect(find.byType(NotesForm), findsNothing);
          expect(find.text('Password is required'), findsOneWidget);
        }
        await _select(tester, 0, 'Google');
        await _select(tester, 1, 'Holder 2');
        await _enter(tester, 'Username', 'unsaved-user');
        await _enter(tester, 'Email address', 'unsaved@example.com');
        await _enter(tester, 'Password *', 'unsaved password');
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Share account details'));
        await tester.pumpAndSettle();
        final draft = tester.widget<NotesForm>(find.byType(NotesForm)).draft;
        expect(draft.platformName, 'Google');
        expect(draft.holderId, 2);
        expect(draft.username, 'unsaved-user');
        expect(draft.email, 'unsaved@example.com');
        expect(draft.password, 'unsaved password');
        await _tap(tester, 'Email account holder');
        expect(fixture.emails.single.path, 'second@example.com');
        expect(
          fixture.emails.single.queryParameters['body'],
          contains('unsaved-user'),
        );
        expect(
          fixture.emails.single.queryParameters['body'],
          isNot(contains('Password:')),
        );
        expect(fixture.accounts.writes, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('repeated account share taps open only one sheet', (
    tester,
  ) async {
    await _mount(
      tester,
      _Fixture(),
      AccountFormScreen(existingAccountData: _account),
    );
    final action = tester
        .widget<CustomIconButton>(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomIconButton &&
                widget.tooltip == 'Share account details',
          ),
        )
        .onPressed!;
    action();
    action();
    await tester.pumpAndSettle();
    expect(find.byType(NotesForm), findsOneWidget);
    await tester.tap(find.byTooltip('Close dialog'));
    await tester.pumpAndSettle();
    expect(find.byType(NotesForm), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'notes, password choice and prepared message match across channels',
    (tester) async {
      final fixture = _Fixture();
      await _mount(tester, fixture, const _NotesLauncher());
      await _tap(tester, 'Open sharing');
      await _enter(tester, 'Notes', 'Hi + & ? # %\nPlease review.');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await _tap(tester, 'Email account holder');
      final withoutPassword = fixture.emails.last.queryParameters['body']!;
      expect(withoutPassword, contains('Notes: Hi + & ? # %\nPlease review.'));
      expect(withoutPassword, isNot(contains('Password:')));
      final toggle = find.byType(SwitchListTile);
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await _tap(tester, 'Email account holder');
      await _tap(tester, 'SMS account holder');
      await _tap(tester, 'Share via\u2026');
      expect(
        fixture.emails.last.queryParameters['body'],
        fixture.messages.single,
      );
      expect(fixture.shared.single.text, fixture.messages.single);
      expect(
        fixture.shared.single.subject,
        fixture.emails.last.queryParameters['subject'],
      );
      expect(
        fixture.shared.single.text,
        endsWith('Password:   secret password  '),
      );
      expect(fixture.shared.single.sharePositionOrigin!.width, greaterThan(0));
      expect(fixture.smsRecipients.single, ['+639171234567']);
      expect(find.text('Sharing opened.'), findsOneWidget);
      await tester.tap(find.byTooltip('Close dialog'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Open sharing');
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      expect(
        tester.widget<TextFormField>(_field('Notes')).controller!.text,
        isEmpty,
      );
    },
  );

  testWidgets('notes validation blocks every channel', (tester) async {
    final fixture = _Fixture();
    await _mount(tester, fixture, const _NotesLauncher());
    await _tap(tester, 'Open sharing');
    await _enter(tester, 'Notes', 'x' * 256);
    tester.testTextInput.hide();
    for (final action in [
      'Email account holder',
      'SMS account holder',
      'Share via\u2026',
    ]) {
      await _tap(tester, action);
      expect(find.text('Must not exceed 255 characters.'), findsOneWidget);
    }
    expect(fixture.emails, isEmpty);
    expect(fixture.messages, isEmpty);
    expect(fixture.shared, isEmpty);
  });

  testWidgets('missing and invalid contacts disable owner actions only', (
    tester,
  ) async {
    final fixture = _Fixture()
      ..ownerData = [_makeHolder(email: null, phone: 'bad')];
    await _mount(tester, fixture, const _NotesLauncher());
    await _tap(tester, 'Open sharing');
    expect(_outline(tester, 'Email account holder').onPressed, isNull);
    expect(_outline(tester, 'SMS account holder').onPressed, isNull);
    expect(find.text('No email address saved.'), findsOneWidget);
    expect(find.text('The saved phone number is invalid.'), findsOneWidget);
    await _tap(tester, 'Share via\u2026');
    expect(fixture.shared, hasLength(1));
    fixture.owners.replace([_makeHolder(email: 'invalid', phone: null)]);
    await tester.pumpAndSettle();
    expect(find.text('The saved email address is invalid.'), findsOneWidget);
    expect(find.text('No phone number saved.'), findsOneWidget);
  });

  testWidgets('editing the holder refreshes recipients while keeping notes', (
    tester,
  ) async {
    final fixture = _Fixture();
    await _mount(tester, fixture, const _NotesLauncher());
    await _tap(tester, 'Open sharing');
    await _enter(tester, 'Notes', 'Keep this message');
    tester.testTextInput.hide();
    await _tap(tester, 'Edit account holder');
    expect(find.text('Save contact fixture'), findsOneWidget);
    await _tap(tester, 'Save contact fixture');
    expect(find.byType(NotesForm), findsOneWidget);
    expect(find.text('To: updated@example.com'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('Notes')).controller!.text,
      'Keep this message',
    );
    await _tap(tester, 'Email account holder');
    expect(fixture.emails.single.path, 'updated@example.com');
    await _tap(tester, 'SMS account holder');
    expect(fixture.smsRecipients.single, ['+639189999999']);
  });

  testWidgets('contact loading, failure and deletion keep independent sharing', (
    tester,
  ) async {
    final fixture = _Fixture();
    fixture.contactsGate = Completer<void>();
    await _mount(tester, fixture, const _NotesLauncher());
    // Open the modal without waiting for an intentionally pending contact load.
    await tester.tap(find.text('Open sharing'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_outline(tester, 'Email account holder').onPressed, isNull);
    fixture.contactsError = StateError('Contact load failed');
    fixture.contactsGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Retry contacts'), findsOneWidget);
    await _tap(tester, 'Share via\u2026');
    expect(fixture.shared, hasLength(1));
    fixture.contactsError = null;
    fixture.ownerData = [];
    await _tap(tester, 'Retry contacts');
    expect(find.textContaining('no longer available'), findsOneWidget);
    expect(_outline(tester, 'Email account holder').onPressed, isNull);
    expect(find.text('Edit account holder'), findsNothing);
  });

  testWidgets('unavailable apps and failures keep notes with useful feedback', (
    tester,
  ) async {
    final fixture = _Fixture()..emailAvailable = false;
    await _mount(tester, fixture, const _NotesLauncher());
    await _tap(tester, 'Open sharing');
    await _enter(tester, 'Notes', 'Do not lose this');
    tester.testTextInput.hide();
    await _tap(tester, 'Email account holder');
    expect(
      find.text(
        'Email is unavailable on this device. Try Share via\u2026 instead.',
      ),
      findsOneWidget,
    );
    fixture.smsCapable = false;
    await _tap(tester, 'SMS account holder');
    expect(
      find.text(
        'SMS is unavailable on this device. Try Share via\u2026 instead.',
      ),
      findsOneWidget,
    );
    fixture.actionError = StateError('Private payload must not leak');
    await _tap(tester, 'Share via\u2026');
    expect(find.textContaining('Unable to open sharing.'), findsOneWidget);
    expect(find.textContaining('Private payload'), findsNothing);
    expect(
      tester.widget<TextFormField>(_field('Notes')).controller!.text,
      'Do not lose this',
    );
  });

  testWidgets(
    'cancelled sharing is neutral and duplicate actions are blocked',
    (tester) async {
      final fixture = _Fixture()..smsResult = 'cancelled';
      await _mount(tester, fixture, const _NotesLauncher());
      await _tap(tester, 'Open sharing');
      await _tap(tester, 'SMS account holder');
      expect(find.text('SMS composer opened.'), findsNothing);
      fixture.shareStatus = ShareResultStatus.dismissed;
      await _tap(tester, 'Share via\u2026');
      expect(find.text('Sharing opened.'), findsNothing);
      fixture.actionGate = Completer<void>();
      final action = _outline(tester, 'Email account holder').onPressed!;
      action();
      action();
      await tester.pump();
      expect(fixture.emails, hasLength(1));
      expect(_outline(tester, 'SMS account holder').onPressed, isNull);
      expect(_outline(tester, 'Edit account holder').onPressed, isNull);
      expect(tester.widget<TextFormField>(_field('Notes')).enabled, isFalse);
      fixture.actionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Email composer opened.'), findsOneWidget);
    },
  );

  testWidgets('closing the modal during an action is safe', (tester) async {
    final fixture = _Fixture()..actionGate = Completer<void>();
    await _mount(tester, fixture, const _NotesLauncher());
    await _tap(tester, 'Open sharing');
    _outline(tester, 'Email account holder').onPressed!();
    await tester.pump();
    await tester.tap(find.byTooltip('Close dialog'));
    await tester.pumpAndSettle();
    fixture.actionGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(NotesForm), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unsupported platform disables SMS but keeps email and share sheet',
    (tester) async {
      final fixture = _Fixture()..smsSupported = false;
      await _mount(tester, fixture, const _NotesLauncher());
      await _tap(tester, 'Open sharing');
      expect(_outline(tester, 'SMS account holder').onPressed, isNull);
      await _tap(tester, 'Email account holder');
      await _tap(tester, 'Share via\u2026');
      expect(fixture.emails, hasLength(1));
      expect(fixture.shared, hasLength(1));
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'Help and sharing fit narrow screens with large text in ${brightness.name}',
      (tester) async {
        final fixture = _Fixture();
        final router = await _mount(
          tester,
          fixture,
          const _NotesLauncher(),
          size: const Size(320, 740),
          scale: 2,
          brightness: brightness,
        );
        await _tap(tester, 'Open sharing');
        await _enter(tester, 'Notes', 'A note');
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Share via\u2026'));
        await tester.pumpAndSettle();
        expect(
          tester.getBottomRight(find.text('Share via\u2026')).dy,
          lessThan(500),
        );
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        await tester.tap(find.byTooltip('Close dialog'));
        await tester.pumpAndSettle();
        router.go(AppRoutes.help);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Open-source licenses'));
        expect(tester.takeException(), isNull);
      },
    );
  }
}

class _NotesLauncher extends StatelessWidget {
  const _NotesLauncher();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: BaseButton(
        text: 'Open sharing',
        onPressed: () => CustomBottomDialog.show<void>(
          context: context,
          title: 'Share account details',
          maxHeightFactor: 0.95,
          isDismissible: false,
          enableDrag: false,
          builder: (_) => const NotesForm(draft: _draft),
        ),
      ),
    ),
  );
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is CustomTextField && widget.label == label,
  ),
  matching: find.byType(TextFormField),
);
OutlineButton _outline(WidgetTester tester, String label) =>
    tester.widget<OutlineButton>(
      find.byWidgetPredicate(
        (widget) => widget is OutlineButton && widget.text == label,
      ),
    );
Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), value);
  await tester.pump();
}

Future<void> _select(WidgetTester tester, int index, String label) async {
  final dropdown = find.descendant(
    of: find.byType(GlobalDropdown<int>).at(index),
    matching: find.byType(DropdownButton<int>),
  );
  await tester.ensureVisible(dropdown);
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<GoRouter> _mount(
  WidgetTester tester,
  _Fixture fixture,
  Widget screen, {
  bool settle = true,
  Size size = const Size(800, 900),
  double scale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  final router = GoRouter(
    initialLocation: '/screen',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
      GoRoute(path: '/screen', builder: (_, _) => screen),
      GoRoute(path: AppRoutes.help, builder: (_, _) => const HelpScreen()),
      GoRoute(
        path: AppRoutes.ownerMutate,
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              child: const Text('Save contact fixture'),
              onPressed: () {
                fixture.ownerData = [
                  _makeHolder(
                    email: 'updated@example.com',
                    phone: '+639189999999',
                  ),
                ];
                fixture.owners.replace(fixture.ownerData);
                context.pop();
              },
            ),
          ),
        ),
      ),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        platformProvider.overrideWith(() => _Platforms()),
        ownerProvider.overrideWith(() => fixture.owners),
        platformAccountsProvider.overrideWith(() => fixture.accounts),
        shareServicesProvider.overrideWithValue(fixture.service),
        appPackageInfoProvider.overrideWith(
          (ref) =>
              fixture.versionGate?.future ??
              Future.value(
                PackageInfo(
                  appName: 'Accountee',
                  packageName: 'com.example.accountee',
                  version: '2.3.4',
                  buildNumber: '56',
                ),
              ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: brightness == Brightness.light
            ? ThemeMode.light
            : ThemeMode.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return router;
}

class _Fixture {
  List<OwnerEntity> ownerData = [
    _holder,
    _makeHolder(id: 2, email: 'second@example.com'),
  ];
  Completer<void>? contactsGate;
  Object? contactsError;
  Completer<PackageInfo>? versionGate;
  Completer<void>? actionGate;
  Object? actionError;
  bool emailAvailable = true;
  bool smsSupported = true;
  bool smsCapable = true;
  String smsResult = 'SMS Sent!';
  ShareResultStatus shareStatus = ShareResultStatus.success;
  final emails = <Uri>[];
  final messages = <String>[];
  final smsRecipients = <List<String>>[];
  final shared = <ShareParams>[];
  late final owners = _Owners(this);
  final accounts = _Accounts();
  late final service = ShareServices(
    SharePlus.instance,
    smsSupported: smsSupported,
    launchEmail: (uri) async {
      emails.add(uri);
      await _wait();
      return emailAvailable;
    },
    canComposeSms: () async => smsCapable,
    composeSms: (body, recipients) async {
      messages.add(body);
      smsRecipients.add(recipients);
      await _wait();
      return smsResult;
    },
    share: (params) async {
      shared.add(params);
      await _wait();
      return ShareResult('', shareStatus);
    },
  );
  Future<void> _wait() async {
    if (actionError != null) throw actionError!;
    await actionGate?.future;
  }
}

class _Owners extends OwnerNotifier {
  _Owners(this.fixture);
  final _Fixture fixture;
  void replace(List<OwnerEntity> holders) {
    state = AsyncData(holders);
  }

  @override
  Future<List<OwnerEntity>> build() async {
    await fixture.contactsGate?.future;
    if (fixture.contactsError != null) throw fixture.contactsError!;
    return fixture.ownerData;
  }
}

class _Platforms extends PlatformNotifier {
  @override
  Future<List<PlatformEntity>> build() async => [
    _platform,
    const PlatformEntity(
      id: 2,
      name: 'Google',
      createdAt: _date,
      updatedAt: _date,
    ),
  ];
}

class _Accounts extends PlatformAccountsNotifier {
  int writes = 0;
  @override
  Future<List<PlatformAccountEntity>> build() async => [_account];
  @override
  Future<bool> createAccount(AccountPayload payload) async {
    writes++;
    return true;
  }

  @override
  Future<bool> updatePlatformAccount({
    required int id,
    required AccountPayload platformAccount,
  }) async {
    writes++;
    return true;
  }
}
