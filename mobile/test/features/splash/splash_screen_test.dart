import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vevahar_book/core/l10n/locale_controller.dart';
import 'package:vevahar_book/core/theme/theme_controller.dart';
import 'package:vevahar_book/core/ui/glass_controller.dart';
import 'package:vevahar_book/data/app_database.dart';
import 'package:vevahar_book/data/repositories/providers.dart';
import 'package:vevahar_book/features/splash/book_splash_painter.dart';
import 'package:vevahar_book/features/splash/splash_controller.dart';
import 'package:vevahar_book/features/splash/splash_screen.dart';
import 'package:vevahar_book/main.dart';

class _InMemoryLocaleStore implements LocalePreferenceStore {
  _InMemoryLocaleStore(this.savedCode);

  String? savedCode;
  Completer<void>? gate;

  @override
  Future<String?> readLanguageCode() async {
    if (gate != null) {
      await gate!.future;
    }
    return savedCode;
  }

  @override
  Future<void> writeLanguageCode(String languageCode) async {
    savedCode = languageCode;
  }
}

class _InMemoryGlassStore implements GlassPreferenceStore {
  _InMemoryGlassStore(this.saved);

  bool? saved;

  @override
  Future<bool?> readGlassEnabled() async => saved;

  @override
  Future<void> writeGlassEnabled(bool enabled) async {
    saved = enabled;
  }
}

class _InMemoryThemeStore implements ThemePreferenceStore {
  _InMemoryThemeStore(this.savedKey);

  String? savedKey;

  @override
  Future<String?> readThemeKey() async => savedKey;

  @override
  Future<void> writeThemeKey(String key) async {
    savedKey = key;
  }
}

class _InMemorySplashStore implements SplashPreferenceStore {
  _InMemorySplashStore({
    this.openingAnimationEnabled = true,
    this.launchCount = 0,
  });

  bool? openingAnimationEnabled;
  int launchCount;

  @override
  Future<bool?> readOpeningAnimationEnabled() async => openingAnimationEnabled;

  @override
  Future<void> writeOpeningAnimationEnabled(bool enabled) async {
    openingAnimationEnabled = enabled;
  }

  @override
  Future<int> readLaunchCount() async => launchCount;

  @override
  Future<void> writeLaunchCount(int count) async {
    launchCount = count;
  }
}

class _FakeLowRamChecker implements LowRamDeviceChecker {
  const _FakeLowRamChecker();

  @override
  Future<bool> isLowRamDevice() async => false;
}

Future<void> _flushMicrotasks(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
}

Future<void> _finishNavigationTransition(WidgetTester tester) async {
  await _flushMicrotasks(tester);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  Future<
      ({
        _InMemorySplashStore splashStore,
        _InMemoryLocaleStore localeStore,
      })> pumpSplashApp(
    WidgetTester tester, {
    String? languageCode = 'en',
    bool openingAnimationEnabled = true,
    int launchCount = 0,
    bool disableAnimations = false,
    Completer<void>? localeGate,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => db.customSelect('SELECT 1').get());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(db.close);
    });

    final splashStore = _InMemorySplashStore(
      openingAnimationEnabled: openingAnimationEnabled,
      launchCount: launchCount,
    );
    final localeStore = _InMemoryLocaleStore(languageCode)..gate = localeGate;

    const app = VevaharBookApp();
    final child = disableAnimations
        ? Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: app,
            ),
          )
        : app;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localePreferenceStoreProvider.overrideWithValue(localeStore),
          glassPreferenceStoreProvider
              .overrideWithValue(_InMemoryGlassStore(false)),
          themePreferenceStoreProvider
              .overrideWithValue(_InMemoryThemeStore('dark')),
          splashPreferenceStoreProvider.overrideWithValue(splashStore),
          lowRamDeviceCheckerProvider
              .overrideWithValue(const _FakeLowRamChecker()),
        ],
        child: child,
      ),
    );
    await _flushMicrotasks(tester);
    return (splashStore: splashStore, localeStore: localeStore);
  }

  testWidgets('navigates to Home after ~1400 ms animation and increments count',
      (WidgetTester tester) async {
    final stores = await pumpSplashApp(tester, launchCount: 0);

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);

    // Mid-animation at 700 ms still shows SplashScreen.
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(SplashScreen), findsOneWidget);

    // Complete 1400 ms storyboard + 200 ms router fade.
    await tester.pump(const Duration(milliseconds: 800));
    await _finishNavigationTransition(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
    expect(stores.splashStore.launchCount, 1);
  });

  testWidgets('uses shorter ~700 ms splash from launch 4 onward',
      (WidgetTester tester) async {
    final stores = await pumpSplashApp(tester, launchCount: 3);

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 750));
    await _finishNavigationTransition(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
    expect(stores.splashStore.launchCount, 4);
  });

  testWidgets('tapping anywhere skips the splash immediately',
      (WidgetTester tester) async {
    await pumpSplashApp(tester, launchCount: 0);
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.tap(find.byType(SplashScreen));
    await _finishNavigationTransition(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
  });

  testWidgets('reduced motion (disableAnimations) completes within 300 ms',
      (WidgetTester tester) async {
    await pumpSplashApp(tester, disableAnimations: true);
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await _finishNavigationTransition(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
  });

  testWidgets('disabling Opening animation in store uses <= 300 ms static fade',
      (WidgetTester tester) async {
    await pumpSplashApp(tester, openingAnimationEnabled: false);
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await _finishNavigationTransition(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
  });

  testWidgets(
      'holds final frame if startup init is slower and navigates once ready',
      (WidgetTester tester) async {
    final gate = Completer<void>();
    await pumpSplashApp(tester, localeGate: gate);

    // Wait longer than 1400 ms while locale initialization is still pending.
    await tester.pump(const Duration(milliseconds: 1800));
    await _flushMicrotasks(tester);
    expect(find.byType(SplashScreen), findsOneWidget);

    // Complete startup init; splash navigates cleanly without restarting.
    gate.complete();
    await _finishNavigationTransition(tester);

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
  });

  testWidgets('disposes AnimationController cleanly when unmounted mid-splash',
      (WidgetTester tester) async {
    await pumpSplashApp(tester, launchCount: 0);
    await tester.pump(const Duration(milliseconds: 300));

    final painterFinder = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is BookSplashPainter,
    );
    expect(painterFinder, findsOneWidget);

    // Unmount SplashScreen mid-animation; Flutter test binding fails automatically
    // if any Ticker or AnimationController remains active.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.takeException(), isNull);
  });
}
