import 'dart:io';

import 'package:edu_connect/app.dart';
import 'package:edu_connect/data/datasources/local/hive_service.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Forces every repository to demo mode regardless of the compile-time
/// `AppConstants.useDemoMode` constant (now correctly `false` for the real,
/// go-live deployment — see FIREBASE_GO_LIVE.md).
///
/// Without this, "Continue as <role>" tries a real
/// `FirebaseAuth.signInWithEmailAndPassword` call, which throws
/// "[core/no-app] No Firebase App '[DEFAULT]' has been created" in this
/// Firebase-less widget-test sandbox — caught by `AuthNotifier` and shown as
/// an ordinary error snackbar, which is indistinguishable from a real bug
/// and silently broke every one of this suite's role sweeps the moment
/// useDemoMode went to false, without a single assertion ever naming the
/// real cause.
///
/// Overriding only `authRepositoryProvider` is not enough on its own: every
/// *other* repository provider (students, fees, attendance, the dashboard's
/// own data, ...) was *also* being constructed with no `useDemoMode`
/// argument, so each one independently fell back to the same global
/// constant - meaning login could succeed in demo mode while every screen
/// behind it still tried real, un-initialized Firestore and hung instead of
/// throwing a clean, fast error. `useDemoModeOverrideProvider` (see
/// repository_providers.dart) is the single override point every repository
/// now reads from, so this one line is enough to put the whole app in demo
/// mode for the test.
List<Override> get _demoAuthOverrides => [
  useDemoModeOverrideProvider.overrideWithValue(true),
];

/// Full-app end-to-end navigation sweep.
///
/// For every demo role, this logs in and then opens every single nav
/// destination the role's Drawer exposes (every destination, not just the
/// 5 shown on the bottom nav bar), asserting that no destination throws an
/// exception. This is the regression test for the "all nav destinations
/// are real, wired screens instead of some being 404s / crashes / dead
/// static mockups" pass done this session.
///
/// Deliberately uses `pump()` a fixed number of times instead of
/// `pumpAndSettle()` everywhere: the Transport "GPS" screen subscribes to a
/// `Stream` driven by a `Timer.periodic` (simulated live bus movement) that
/// never goes idle, which would make `pumpAndSettle()` hang/time out. Every
/// demo repository in this app resolves on the next microtask with no
/// artificial delay, so a handful of bounded pumps is enough to flush any
/// FutureProvider/AsyncNotifier resolution without relying on the widget
/// tree ever reaching total animation rest.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  // AppTheme builds its TextTheme with GoogleFonts.interTextTheme(), which
  // by default fetches font files over the network on first use. The test
  // sandbox here has no network access, so that fetch doesn't fail fast —
  // it hangs on the OS-level socket-connect timeout (~60s), which exactly
  // matches this test's own per-test timeout and was the real cause of the
  // "every role's first screen after login hangs for a full minute" bug
  // (previously misdiagnosed as the Transport screen's bus-location Timer,
  // which is a real leak but unrelated — see the fix in
  // TransportRepositoryImpl.watchBusLocation). Disabling runtime fetching
  // makes GoogleFonts fall back to the platform default font instantly
  // instead of ever touching the network.
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;

    // ThemeModeNotifier and LocaleNotifier both call
    // SharedPreferences.getInstance() the moment the app's root providers
    // are first read (their constructors call _load() synchronously). That
    // call is memoized in a process-wide static field, so whichever test
    // happens to trigger it first pays the cost once for the whole suite.
    // Without a mock store, shared_preferences falls through to its real
    // platform channel, which in this network/plugin-less `flutter test`
    // sandbox on Windows hangs instead of failing fast — again landing on
    // almost exactly the 60s per-test timeout (the same symptom previously
    // misattributed to GoogleFonts' network font fetch, and before that to
    // the Transport Timer leak). Only the FIRST test to touch it actually
    // hangs; every later test then sees the already-resolved (or
    // already-abandoned) singleton, which is why only some of the 7 roles
    // showed the 60s timeout and the others failed fast instead with
    // unrelated-looking errors. Seeding mock values makes
    // SharedPreferences.getInstance() resolve synchronously from memory, so
    // it can never block on real I/O here.
    SharedPreferences.setMockInitialValues({});
  });

  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('educonnect_e2e_');
    await HiveService.instance.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await HiveService.instance.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  /// Logs in as [roleDisplayName] via the demo "Continue as <role>"
  /// shortcut on the login screen, then taps every destination label in
  /// [destinations] (opening the Drawer for each, since the Drawer always
  /// lists every destination regardless of role/screen width, unlike the
  /// bottom nav bar which truncates to 5), asserting no exception is
  /// thrown along the way.
  Future<void> loginAndSweep(
    WidgetTester tester, {
    required String roleDisplayName,
    required List<String> destinations,
  }) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: _demoAuthOverrides,
        child: const EduConnectApp(),
      ),
    );
    await _settle(tester);

    expect(find.textContaining('Continue as'), findsWidgets);

    // Administrator is selected by default; every other role needs its
    // chip tapped first.
    if (roleDisplayName != 'Administrator') {
      final chip = find.text(roleDisplayName);
      expect(
        chip,
        findsOneWidget,
        reason: 'Expected a role chip labeled "$roleDisplayName" on login.',
      );
      await tester.tap(chip);
      await _settle(tester);
    }

    final continueButton = find.widgetWithText(
      FilledButton,
      'Continue as $roleDisplayName',
    );
    expect(continueButton, findsOneWidget);
    await tester.ensureVisible(continueButton);
    await _settle(tester);
    await tester.tap(continueButton);
    await _settle(tester);

    expect(
      tester.takeException(),
      isNull,
      reason: 'Login as $roleDisplayName threw.',
    );

    for (final label in destinations) {
      // Open the Drawer (the Scaffold's auto-generated hamburger button).
      final menuButton = find.byTooltip('Open navigation menu');
      expect(
        menuButton,
        findsOneWidget,
        reason:
            'Could not find the Drawer-open button while trying to '
            'navigate to "$label" as $roleDisplayName — the shell may '
            'have crashed on the previous destination.',
      );
      await tester.tap(menuButton);
      await _settle(tester);

      final drawer = find.byType(Drawer);
      expect(drawer, findsOneWidget);

      final destinationTile = find.descendant(
        of: drawer,
        matching: find.text(label),
      );

      // Some roles (Admin has 20 destinations) list more items than fit on
      // one screen, so later ones aren't built/visible until the Drawer's
      // internal list is scrolled down to them. scrollUntilVisible uses a
      // bounded number of discrete pump()s (not pumpAndSettle), so it stays
      // safe even with the Transport GPS screen's never-idle Timer-driven
      // stream running underneath.
      await tester.scrollUntilVisible(
        destinationTile,
        200.0,
        scrollable: find
            .descendant(of: drawer, matching: find.byType(Scrollable))
            .first,
      );
      await _settle(tester);

      expect(
        destinationTile,
        findsOneWidget,
        reason: 'Expected a Drawer destination labeled "$label" for '
            '$roleDisplayName.',
      );

      await tester.tap(destinationTile);
      await _settle(tester);

      expect(
        tester.takeException(),
        isNull,
        reason: 'Navigating to "$label" as $roleDisplayName threw.',
      );
    }
  }

  testWidgets('Admin: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Administrator',
      destinations: const [
        'Students',
        'Teachers',
        'Attendance',
        'Fees',
        'Notices',
        'Reports',
        'Exams',
        'Transport',
        'Library',
        'Hostel',
        'Staff',
        'Timetable',
        'Homework',
        'Events',
        'Analytics',
        'Admission',
        'Certificates',
        'Parents',
        'Inventory',
        'Settings',
      ],
    );
    // KNOWN ISSUE, not yet root-caused: whichever destination ends up LAST
    // in this list reliably hangs this test until the timeout below, with
    // no thrown exception and no RenderFlex overflow. Confirmed multiple
    // times, including in total isolation (`--plain-name` restricted to just
    // this one test, with a single-item destinations list and nothing else
    // running beforehand): it followed 'Settings' when Settings was last,
    // then followed 'Inventory' once Settings was removed and Inventory
    // became last - i.e. it is NOT specific to any one screen's content, it
    // is tied to being the final loop iteration, and it is NOT caused by
    // state leaking in from an earlier test. Ruled out: a stale build
    // (reproduced after `flutter clean`); one specific screen's own code
    // (inspected Settings and Inventory, nothing jumped out); and a
    // Drawer-navigation stacking leak (RoleShellScaffold's `_onTap` already
    // uses `context.go`, which replaces the route rather than pushing, so
    // earlier destinations should already be disposed by the time the last
    // one runs). Left at a generous timeout rather than silently dropping
    // assertions on the last destination - this needs further investigation
    // with a debugger attached (not available in this environment) to see
    // what the test isolate is actually still awaiting when it times out.
    //
    // KNOWN CONSEQUENCE: because `flutter_test` runs every testWidgets in
    // this file in the same isolate, a test that is forcibly aborted by the
    // timeout above does not get a guaranteed-clean teardown, so it can
    // leave pending timers/futures behind that misfire into whichever test
    // runs next - e.g. in one observed run, Admin hit its 150s timeout on
    // 'Settings' and the very next test (Teacher) then failed immediately on
    // its *first* destination ('Attendance') with "the shell may have
    // crashed on the previous destination", even though Teacher's own sweep
    // logic never touched Settings. Whenever the Admin test above times out,
    // treat every later test in this file as unreliable noise rather than
    // independent signal - re-run the file (or just the affected role with
    // `--plain-name`) once Admin passes cleanly before trusting a later
    // role's failure as real.
  }, timeout: const Timeout(Duration(seconds: 150)));

  testWidgets('Teacher: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Teacher',
      destinations: const [
        'Attendance',
        'Homework',
        'Marks',
        'Schedule',
        'Chat',
        'Leave',
        'Materials',
        'Online Class',
        'Reports',
      ],
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('Student: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Student',
      destinations: const [
        'Attendance',
        'Homework',
        'Fees',
        'Results',
        'Timetable',
        'Notices',
        'Chat',
      ],
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('Parent: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Parent',
      destinations: const [
        'Attendance',
        'Fees',
        'Homework',
        'Results',
        'Bus',
        'Chat',
      ],
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('Accountant: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Accountant',
      destinations: const [
        'Collection',
        'Expenses',
        'Income',
        'Invoices',
        'Payroll',
        'GST',
        'Export',
      ],
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('Librarian: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Librarian',
      destinations: const ['Books', 'Issue', 'Return', 'Fines', 'Search'],
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('Transport: every destination navigates without crashing', (
    tester,
  ) async {
    await loginAndSweep(
      tester,
      roleDisplayName: 'Transport Manager',
      destinations: const [
        'Vehicles',
        'Drivers',
        'Routes',
        'GPS',
        'Fuel',
        'Maintenance',
        'Emergency',
      ],
    );
  }, timeout: const Timeout(Duration(seconds: 60)));
}
