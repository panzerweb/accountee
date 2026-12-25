import 'dart:async';

import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:accountee/core/router/app_routes.dart';
import 'package:accountee/core/styles/app_theme.dart';
import 'package:accountee/features/owner/data/models/owner_payload.dart';
import 'package:accountee/features/owner/domain/entity/owner_entity.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_notifier.dart';
import 'package:accountee/features/owner/presentation/riverpod/owner_provider.dart';
import 'package:accountee/features/owner/presentation/screens/owner_form_screen.dart';
import 'package:accountee/features/owner/presentation/screens/owners_screen.dart';
import 'package:accountee/features/platformaccounts/data/models/account_payload.dart';
import 'package:accountee/features/platformaccounts/domain/entity/platform_account_entity.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_notifier.dart';
import 'package:accountee/features/platformaccounts/presentation/riverpod/platform_accounts_provider.dart';
import 'package:accountee/features/platformaccounts/presentation/screens/account_form_screen.dart';
import 'package:accountee/features/platformaccounts/presentation/screens/accounts_screen.dart';
import 'package:accountee/features/platforms/domain/entity/platform_entity.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_notifier.dart';
import 'package:accountee/features/platforms/presentation/riverpod/platform_provider.dart';
import 'package:accountee/features/platforms/presentation/screens/platform_form_screen.dart';
import 'package:accountee/features/platforms/presentation/screens/platform_screens.dart';
import 'package:accountee/shared/widgets/custom_text_field.dart';
import 'package:accountee/shared/widgets/global_dropdown.dart';
import 'package:accountee/shared/widgets/global_list_tile.dart';
import 'package:accountee/shared/widgets/global_search_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _date = '2026-12-25T10:00:00';
const _platform = PlatformEntity(
  id: 1,
  name: 'GitHub',
  createdAt: _date,
  updatedAt: '2026-12-26T10:00:00',
);
final _owner = OwnerEntity(
  id: 1,
  name: 'Ada Lovelace',
  email: 'ada@example.com',
  phoneNumber: '+639171234567',
  createdAt: _date,
  updatedAt: _date,
);
final _account = PlatformAccountEntity(
  id: 1,
  platform: _platform,
  owner: _owner,
  username: 'ada-dev',
  email: 'work@example.com',
  password: 'secret-password',
  platformCodes: 'secret-recovery-code',
  createdAt: _date,
  updatedAt: _date,
);

enum _Module {
  accounts('accounts', 'account'),
  holders('account holders', 'account holder'),
  platforms('platforms', 'platform');

  const _Module(this.plural, this.singular);
  final String plural;
  final String singular;

  Widget get list => switch (this) {
    accounts => const AccountsScreen(),
    holders => const OwnersScreen(),
    platforms => const PlatformScreens(),
  };

  Widget form({bool editing = false}) => switch (this) {
    accounts => AccountFormScreen(
      existingAccountData: editing ? _account : null,
    ),
    holders => OwnerFormScreen(existingOwnerData: editing ? _owner : null),
    platforms => PlatformFormScreen(
      existingPlatform: editing ? _platform : null,
    ),
  };

  List<String> get queries => switch (this) {
    accounts => [' GITHUB ', 'LOVELACE', 'ADA-DEV', 'WORK@EXAMPLE'],
    holders => [' LOVELACE ', 'ADA@EXAMPLE', '9171234567'],
    platforms => [' GITHUB '],
  };
}

void main() {
  for (final module in _Module.values) {
    group(module.plural, () {
      testWidgets('searches identifying properties and clears no results', (
        tester,
      ) async {
        final fixture = _Fixture();
        await _mount(tester, fixture, module.list);
        for (final query in module.queries) {
          await _search(tester, query);
          expect(find.byType(GlobalListTile), findsOneWidget);
        }
        final source = fixture.source(module);
        source.gate = Completer<void>();
        final loads = source.loads;
        await _pullToRefresh(tester, settle: false);
        expect(source.loads, greaterThan(loads));
        expect(find.byType(GlobalListTile), findsOneWidget);
        source.gate!.complete();
        await tester.pumpAndSettle();
        await _search(tester, 'nothing matches');
        expect(find.text('No matching ${module.plural}'), findsOneWidget);
        expect(find.byType(GlobalListTile), findsNothing);
        await tester.ensureVisible(find.text('Clear search'));
        await tester.tap(find.text('Clear search'));
        await tester.pumpAndSettle();
        expect(find.byType(GlobalListTile), findsOneWidget);
      });

      testWidgets('loading, retry and empty states stay refreshable', (
        tester,
      ) async {
        final fixture = _Fixture();
        final source = fixture.source(module);
        source.gate = Completer<void>();
        await _mount(tester, fixture, module.list, settle: false);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        source.error = const LocalDataException('Please retry.');
        source.gate!.complete();
        await tester.pumpAndSettle();
        expect(find.text('Unable to load ${module.plural}'), findsOneWidget);
        source.error = null;
        source.clear();
        await tester.ensureVisible(find.text('Try again'));
        await tester.tap(find.text('Try again'));
        await tester.pumpAndSettle();
        expect(find.text('No ${module.plural} yet'), findsOneWidget);
        final loads = source.loads;
        await _pullToRefresh(tester);
        expect(source.loads, greaterThan(loads));
      });

      testWidgets('tile and add button navigate using existing routes', (
        tester,
      ) async {
        final fixture = _Fixture();
        final router = await _mount(tester, fixture, module.list);
        await tester.tap(find.byType(GlobalListTile));
        await tester.pumpAndSettle();
        expect(find.text('Edit destination'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        expect(find.text('Add destination'), findsOneWidget);
      });

      testWidgets('delete handles cancellation, failure and success', (
        tester,
      ) async {
        final fixture = _Fixture();
        await _mount(tester, fixture, module.list);
        final writes = fixture.writes(module);
        await _swipe(tester);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(writes.deletes, 0);
        expect(find.byType(GlobalListTile), findsOneWidget);
        writes.succeed = false;
        await _swipe(tester);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.text('Unable to load ${module.plural}'), findsOneWidget);
        expect(find.text('Operation failed. Please retry.'), findsWidgets);
        await tester.ensureVisible(find.text('Try again'));
        await tester.tap(find.text('Try again'));
        await tester.pumpAndSettle();
        expect(find.byType(GlobalListTile), findsOneWidget);
        writes.succeed = true;
        await _swipe(tester);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.byType(GlobalListTile), findsNothing);
        expect(find.text('No ${module.plural} yet'), findsOneWidget);
        expect(writes.deletes, 2);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'create validates, prevents duplicates and retains failed entries',
        (tester) async {
          final fixture = _Fixture();
          final writes = fixture.writes(module);
          await _mount(tester, fixture, module.form());
          await tester.tap(find.text('Save ${module.singular}'));
          await tester.pumpAndSettle();
          expect(writes.saves, 0);
          expect(
            find.textContaining('required', findRichText: true),
            findsWidgets,
          );
          await _fill(tester, module);
          writes.succeed = false;
          writes.gate = Completer<void>();
          final submit = tester
              .widget<FilledButton>(find.byType(FilledButton))
              .onPressed!;
          await tester.tap(find.text('Save ${module.singular}'));
          await tester.pump();
          submit();
          expect(find.text('Saving...'), findsOneWidget);
          expect(find.byType(LinearProgressIndicator), findsOneWidget);
          final save = tester.widget<FilledButton>(find.byType(FilledButton));
          expect(save.onPressed, isNull);
          expect(
            tester
                .widget<TextFormField>(
                  _field(
                    module == _Module.accounts
                        ? 'Username'
                        : module == _Module.holders
                        ? 'Full name *'
                        : 'Platform name *',
                  ),
                )
                .enabled,
            isFalse,
          );
          expect(writes.saves, 1);
          writes.gate!.complete();
          await tester.pumpAndSettle();
          expect(find.text('Operation failed. Please retry.'), findsOneWidget);
          expect(find.text('Home'), findsNothing);
          final label = module == _Module.accounts
              ? 'Username'
              : module == _Module.holders
              ? 'Full name *'
              : 'Platform name *';
          expect(
            tester.widget<TextFormField>(_field(label)).controller!.text,
            isNotEmpty,
          );
          writes.succeed = true;
          await tester.tap(find.text('Save ${module.singular}'));
          await tester.pumpAndSettle();
          expect(find.text('Home'), findsOneWidget);
          expect(writes.saves, 2);
          expect(writes.updatedId, isNull);
        },
      );

      testWidgets('edit prefills values and updates the existing record', (
        tester,
      ) async {
        final fixture = _Fixture();
        await _mount(tester, fixture, module.form(editing: true));
        final label = module == _Module.accounts
            ? 'Username'
            : module == _Module.holders
            ? 'Full name *'
            : 'Platform name *';
        final value = module == _Module.accounts
            ? 'ada-dev'
            : module == _Module.holders
            ? 'Ada Lovelace'
            : 'GitHub';
        expect(
          tester.widget<TextFormField>(_field(label)).controller!.text,
          value,
        );
        if (module == _Module.accounts) {
          expect(
            tester
                .widget<TextField>(
                  find.descendant(
                    of: _field('Password *'),
                    matching: find.byType(TextField),
                  ),
                )
                .obscureText,
            isTrue,
          );
          expect(
            tester
                .widget<TextFormField>(_field('Platform codes'))
                .controller!
                .text,
            'secret-recovery-code',
          );
          expect(
            tester
                .widget<GlobalDropdown<int>>(
                  find.byType(GlobalDropdown<int>).first,
                )
                .value,
            1,
          );
        }
        await tester.tap(find.text('Update ${module.singular}'));
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsOneWidget);
        expect(fixture.writes(module).updatedId, 1);
      });

      for (final brightness in Brightness.values) {
        testWidgets(
          'list supports narrow layouts and large text in ${brightness.name}',
          (tester) async {
            await _mount(
              tester,
              _Fixture(),
              module.list,
              size: const Size(320, 640),
              scale: 2,
              brightness: brightness,
            );
            expect(tester.takeException(), isNull);
            await tester.drag(
              find.byType(CustomScrollView),
              const Offset(0, -400),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'form stays scrollable above keyboard in ${brightness.name}',
          (tester) async {
            await _mount(
              tester,
              _Fixture(),
              module.form(editing: true),
              size: const Size(320, 740),
              scale: 2,
              brightness: brightness,
            );
            tester.view.viewInsets = const FakeViewPadding(bottom: 260);
            await tester.pumpAndSettle();
            final button = find.text('Update ${module.singular}');
            expect(tester.getBottomRight(button).dy, lessThan(480));
            await tester.drag(
              find.byType(SingleChildScrollView).first,
              const Offset(0, -600),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    });
  }

  testWidgets('account tiles show identifiers but never secrets', (
    tester,
  ) async {
    final fixture = _Fixture();
    await _mount(tester, fixture, const AccountsScreen());
    final tile = tester.widget<GlobalListTile>(find.byType(GlobalListTile));
    expect(tile.title, 'GitHub');
    expect(
      tile.subtitle,
      'Holder: Ada Lovelace\nUsername: ada-dev\nEmail: work@example.com',
    );
    expect(find.textContaining('secret-'), findsNothing);
    await _search(tester, 'secret-password');
    expect(find.byType(GlobalListTile), findsNothing);
    await _search(tester, 'secret-recovery-code');
    expect(find.byType(GlobalListTile), findsNothing);
  });

  testWidgets('optional tile values never render null or blank labels', (
    tester,
  ) async {
    final fixture = _Fixture();
    fixture.owners.items = [
      OwnerEntity(
        id: 2,
        name: 'No contacts',
        phoneNumber: ' ',
        email: null,
        createdAt: _date,
        updatedAt: _date,
      ),
    ];
    await _mount(tester, fixture, const OwnersScreen());
    expect(
      tester.widget<GlobalListTile>(find.byType(GlobalListTile)).subtitle,
      'No contact details',
    );
    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('account tiles omit missing username and email', (tester) async {
    final fixture = _Fixture();
    fixture.accounts.source.items = [
      PlatformAccountEntity(
        id: 2,
        platform: _platform,
        owner: _owner,
        username: ' ',
        password: 'secret',
        createdAt: _date,
        updatedAt: _date,
      ),
    ];
    await _mount(tester, fixture, const AccountsScreen());
    expect(
      tester.widget<GlobalListTile>(find.byType(GlobalListTile)).subtitle,
      'Holder: Ada Lovelace',
    );
  });

  testWidgets('platform dates are readable and invalid dates are omitted', (
    tester,
  ) async {
    final fixture = _Fixture();
    fixture.platforms.items.add(
      const PlatformEntity(
        id: 2,
        name: 'Undated',
        createdAt: 'invalid',
        updatedAt: 'invalid',
      ),
    );
    await _mount(tester, fixture, const PlatformScreens());
    final tiles = tester
        .widgetList<GlobalListTile>(find.byType(GlobalListTile))
        .toList();
    expect(
      tiles.first.subtitle,
      'Created: Dec 25, 2026\nUpdated: Dec 26, 2026',
    );
    expect(tiles.last.subtitle, isNull);
  });

  testWidgets('long list remains lazy and search survives refresh', (
    tester,
  ) async {
    final fixture = _Fixture();
    fixture.platforms.items = List.generate(
      100,
      (i) => PlatformEntity(
        id: i,
        name: 'Platform $i',
        createdAt: _date,
        updatedAt: _date,
      ),
    );
    await _mount(
      tester,
      fixture,
      const PlatformScreens(),
      size: const Size(1440, 900),
    );
    expect(find.byType(GlobalListTile).evaluate().length, lessThan(20));
    expect(tester.getSize(find.byType(CustomScrollView)).width, 960);
    await tester.scrollUntilVisible(
      find.text('Platform 99'),
      600,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 40,
    );
    expect(find.text('Platform 99'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 20000));
    await tester.pumpAndSettle();
    await _search(tester, 'Platform 99');
    await _pullToRefresh(tester);
    expect(find.byType(GlobalListTile), findsOneWidget);
    expect(
      tester.widget<GlobalListTile>(find.byType(GlobalListTile)).title,
      'Platform 99',
    );
  });

  testWidgets('account requirements support empty, loading and retry', (
    tester,
  ) async {
    final fixture = _Fixture();
    fixture.platforms.gate = Completer<void>();
    await _mount(tester, fixture, const AccountFormScreen(), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    fixture.platforms.error = const LocalDataException('Dependency failed');
    fixture.platforms.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Unable to load account information'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    fixture.platforms.error = null;
    fixture.platforms.items.clear();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(
      find.text('Create a platform before adding an account.'),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('account dropdowns select IDs and preserve credential payloads', (
    tester,
  ) async {
    final fixture = _Fixture();
    await _mount(tester, fixture, const AccountFormScreen());
    await _fill(tester, _Module.accounts);
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    expect(fixture.accounts.payload!.platform.id, 1);
    expect(fixture.accounts.payload!.owner.id, 1);
    expect(fixture.accounts.payload!.username, 'new-user');
    expect(fixture.accounts.payload!.email, isNull);
    expect(fixture.accounts.payload!.password, '  literal password  ');
    expect(fixture.accounts.payload!.platformCodes, '  recovery code  ');
  });

  testWidgets('holder email and phone keep existing validation rules', (
    tester,
  ) async {
    final fixture = _Fixture();
    await _mount(tester, fixture, const OwnerFormScreen());
    await _enter(tester, 'Full name *', 'New holder');
    await _enter(tester, 'Email address *', 'invalid');
    await _enter(tester, 'Phone number', 'abc');
    await tester.tap(find.text('Save account holder'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter a valid phone number.'), findsOneWidget);
    expect(fixture.owners.writes.saves, 0);
  });
}

Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is CustomTextField && widget.label == label,
  ),
  matching: find.byType(TextFormField),
);

Future<void> _enter(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), value);
  await tester.pump();
}

Future<void> _fill(WidgetTester tester, _Module module) async {
  switch (module) {
    case _Module.platforms:
      await _enter(tester, 'Platform name *', 'New service');
    case _Module.holders:
      await _enter(tester, 'Full name *', 'New holder');
      await _enter(tester, 'Email address *', 'new@example.com');
    case _Module.accounts:
      for (final hint in ['Select a platform', 'Select an account holder']) {
        final dropdown = find.ancestor(
          of: find.text(hint),
          matching: find.byType(DropdownButton<int>),
        );
        await tester.ensureVisible(dropdown);
        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        await tester.tap(
          find
              .text(hint == 'Select a platform' ? 'GitHub' : 'Ada Lovelace')
              .last,
        );
        await tester.pumpAndSettle();
      }
      await _enter(tester, 'Username', 'new-user');
      await _enter(tester, 'Password *', '  literal password  ');
      await _enter(tester, 'Platform codes', '  recovery code  ');
  }
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String value) async {
  final input = find.descendant(
    of: find.byType(GlobalSearchBar),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(input);
  await tester.enterText(input, value);
  await tester.pump(const Duration(milliseconds: 400));
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
}

Future<void> _swipe(WidgetTester tester) async {
  final row = find
      .ancestor(
        of: find.byType(GlobalListTile),
        matching: find.byType(Dismissible),
      )
      .first;
  await tester.ensureVisible(row);
  await tester.drag(row, const Offset(-700, 0));
  await tester.pumpAndSettle();
}

Future<void> _pullToRefresh(WidgetTester tester, {bool settle = true}) async {
  final scrollView = find.byType(CustomScrollView);
  final scrollable = find.descendant(
    of: scrollView,
    matching: find.byType(Scrollable),
  );
  tester.state<ScrollableState>(scrollable.first).position.jumpTo(0);
  await tester.pump();
  await tester.dragFrom(
    tester.getTopLeft(scrollView) + const Offset(100, 20),
    const Offset(0, 350),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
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
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('Home')),
      ),
      GoRoute(path: '/screen', builder: (_, _) => screen),
      for (final path in [
        AppRoutes.accountMutate,
        AppRoutes.ownerMutate,
        AppRoutes.platformMutate,
      ])
        GoRoute(
          path: path,
          builder: (_, state) => Scaffold(
            body: Text(
              state.extra == null ? 'Add destination' : 'Edit destination',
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
        platformProvider.overrideWith(() => fixture.platforms),
        ownerProvider.overrideWith(() => fixture.owners),
        platformAccountsProvider.overrideWith(() => fixture.accounts),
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
  router.push('/screen');
  await tester.pump();
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return router;
}

class _Writes {
  bool succeed = true;
  int saves = 0;
  int deletes = 0;
  int? updatedId;
  Completer<void>? gate;
}

class _Source<T> {
  _Source(this.items);
  List<T> items;
  Object? error;
  Completer<void>? gate;
  int loads = 0;
  final writes = _Writes();

  void clear() => items = [];

  Future<List<T>> load() async {
    loads++;
    await gate?.future;
    if (error != null) throw error!;
    return List.of(items);
  }
}

mixin _Operations<T> on AsyncNotifier<List<T>> {
  _Source<T> get source;

  Future<bool> perform({
    bool delete = false,
    int? updatedId,
    List<T> Function()? result,
  }) async {
    final writes = source.writes;
    if (delete) {
      writes.deletes++;
    } else {
      writes.saves++;
    }
    writes.updatedId = updatedId;
    state = const AsyncLoading();
    await writes.gate?.future;
    if (writes.succeed) {
      if (result != null) source.items = result();
      state = AsyncData(List.of(source.items));
    } else {
      // A real failed mutation loses its previous AsyncData. Retry restores it.
      state = AsyncError(
        const LocalDataException('Operation failed. Please retry.'),
        StackTrace.current,
      );
    }
    return writes.succeed;
  }
}

class _Platforms extends PlatformNotifier with _Operations<PlatformEntity> {
  @override
  final source = _Source([_platform]);
  List<PlatformEntity> get items => source.items;
  set items(List<PlatformEntity> items) => source.items = items;
  Completer<void>? get gate => source.gate;
  set gate(Completer<void>? gate) => source.gate = gate;
  set error(Object? error) => source.error = error;
  @override
  Future<List<PlatformEntity>> build() => source.load();
  @override
  Future<bool> createPlatform(String name) => perform();
  @override
  Future<bool> updatePlatform({required int id, required String name}) =>
      perform(updatedId: id);
  @override
  Future<bool> deletePlatform({required int id}) => perform(
    delete: true,
    result: () => items.where((item) => item.id != id).toList(),
  );
}

class _Owners extends OwnerNotifier with _Operations<OwnerEntity> {
  @override
  final source = _Source([_owner]);
  List<OwnerEntity> get items => source.items;
  set items(List<OwnerEntity> items) => source.items = items;
  _Writes get writes => source.writes;
  @override
  Future<List<OwnerEntity>> build() => source.load();
  @override
  Future<bool> createOwner(OwnerPayload owner) => perform();
  @override
  Future<bool> updateOwner({required int id, required OwnerPayload owner}) =>
      perform(updatedId: id);
  @override
  Future<bool> deleteOwner({required int id}) => perform(
    delete: true,
    result: () => items.where((item) => item.id != id).toList(),
  );
}

class _Accounts extends PlatformAccountsNotifier
    with _Operations<PlatformAccountEntity> {
  @override
  final source = _Source([_account]);
  AccountPayload? payload;
  @override
  Future<List<PlatformAccountEntity>> build() => source.load();
  @override
  Future<bool> createAccount(AccountPayload platformAccount) {
    payload = platformAccount;
    return perform();
  }

  @override
  Future<bool> updatePlatformAccount({
    required int id,
    required AccountPayload platformAccount,
  }) {
    payload = platformAccount;
    return perform(updatedId: id);
  }

  @override
  Future<bool> deletePlatformAccount({required int id}) => perform(
    delete: true,
    result: () => source.items.where((item) => item.id != id).toList(),
  );
}

class _Fixture {
  final platforms = _Platforms();
  final owners = _Owners();
  final accounts = _Accounts();
  _Source<Object?> source(_Module module) => switch (module) {
    _Module.accounts => accounts.source,
    _Module.holders => owners.source,
    _Module.platforms => platforms.source,
  };
  _Writes writes(_Module module) => source(module).writes;
}
