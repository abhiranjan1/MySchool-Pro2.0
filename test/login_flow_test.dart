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
/// go-live deployment). Without this, "Continue as Administrator" tries a
/// real `FirebaseAuth` call that throws "[core/no-app]" in this
/// Firebase-less widget-test sandbox, and every other repository the
/// dashboard reads from (students, fees, attendance, ...) tries real,
/// un-initialized Firestore too. See `useDemoModeOverrideProvider` in
/// repository_providers.dart for the single override point every
/// repository now reads from.
List<Override> get _demoAuthOverrides => [
  useDemoModeOverrideProvider.overrideWithValue(true),
];

/// End-to-end regression test for the demo login flow.
///
/// This exercises exactly the path that was broken by two real bugs fixed
/// in this session:
///  1. Splash screen hung forever because a Riverpod provider was mutated
///     synchronously during initState (fixed via Future.microtask).
///  2. Every login attempt crashed with "[core/no-app] No Firebase App
///     '[DEFAULT]' has been created" because FirebaseAuthRemoteDataSource
///     eagerly resolved FirebaseAuth.instance in its constructor, even in
///     demo mode where Firebase is never actually configured (fixed by
///     resolving it lazily).
///
/// If either regresses, this test will hang/time out or throw, catching the
/// bug before it reaches a real user.
///
/// Uses bounded `pump()`s instead of `pumpAndSettle()` once past the login
/// screen, for the same reason as `full_app_navigation_test.dart`: the
/// Admin Dashboard this test navigates to keeps something animating
/// indefinitely (e.g. the fee-collection line chart's draw-in animation, or
/// a shimmer placeholder), so `pumpAndSettle()` never finds a moment with no
/// frame scheduled and hangs until the test's own timeout — which, before
/// this test ever reached the real dashboard (see the auth/Firestore demo-
/// mode fixes this test now depends on), had simply never been exercised
/// long enough to notice.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  // AppTheme's TextTheme uses GoogleFonts.interTextTheme(), which fetches
  // font files over the network by default — and hangs rather than failing
  // fast when there's no network access, as in this test sandbox. See the
  // matching comment in full_app_navigation_test.dart for the full story.
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;

    // ThemeModeNotifier/LocaleNotifier call SharedPreferences.getInstance()
    // as soon as the app's root providers are read. Without a seeded mock
    // store that falls through to a real platform channel, which can hang
    // instead of failing fast in this plugin-less sandbox. See the matching
    // comment in full_app_navigation_test.dart for the full story.
    SharedPreferences.setMockInitialValues({});
  });

  // The real app initializes Hive (local/offline storage) in main() before
  // runApp(). Widget tests never run main(), so without this, every demo
  // login would silently fail inside AuthLocalDataSourceImpl.cacheUser()
  // ("HiveService not initialized") - caught by AuthNotifier and shown only
  // as an error snackbar, which looks identical to the Firebase crash this
  // test was written to catch. initForTesting() avoids needing the
  // path_provider platform channel that Hive.initFlutter() requires.
  late Directory tempDir;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('educonnect_test_');
    await HiveService.instance.initForTesting(tempDir.path);
  });

  tearDown(() async {
    await HiveService.instance.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
    'demo login as Administrator reaches the Admin Dashboard',
    (tester) async {
      // Use a realistic phone-sized surface (the default 800x600 test
      // surface is shorter than the login screen's content, which hides
      // the demo-login button below the fold and also makes layout
      // overflows easy to miss).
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

      // Let the splash screen's bootstrap microtask run and the router
      // settle on the login screen (no session cached yet).
      await _settle(tester);

      expect(find.text('Sign In'), findsWidgets);
      expect(find.textContaining('Continue as'), findsWidgets);

      // Use the demo "Continue as <role>" shortcut for Administrator, which
      // is selected by default on the login screen.
      final continueButton = find.widgetWithText(
        FilledButton,
        'Continue as Administrator',
      );
      expect(
        continueButton,
        findsOneWidget,
        reason:
            'Expected the default-selected role on the login screen to be '
            'Administrator; if this fails, select the Administrator role '
            'chip first.',
      );

      await tester.ensureVisible(continueButton);
      await _settle(tester);
      await tester.tap(continueButton);
      await _settle(tester);

      // A failed login would leave us on the login screen with an error
      // snackbar (e.g. the "[core/no-app]" crash this test guards against)
      // instead of navigating to the dashboard.
      expect(
        find.text('Quick Modules'),
        findsOneWidget,
        reason:
            'Login did not reach the Admin Dashboard. Check for an error '
            'snackbar on the login screen (e.g. a Firebase/[core/no-app] '
            'crash) - this is the exact failure mode this test guards '
            'against.',
      );
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
