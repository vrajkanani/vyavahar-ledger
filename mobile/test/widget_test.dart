import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vevahar_book/core/l10n/locale_controller.dart';
import 'package:vevahar_book/core/theme/text_scale_controller.dart';
import 'package:vevahar_book/core/theme/theme_controller.dart';
import 'package:vevahar_book/core/ui/glass_controller.dart';
import 'package:vevahar_book/core/ui/glass_surface.dart';
import 'package:vevahar_book/core/ui/language_menu_button.dart';
import 'package:vevahar_book/data/app_database.dart';
import 'package:vevahar_book/data/repositories/providers.dart';
import 'package:vevahar_book/main.dart';

class _InMemoryLocaleStore implements LocalePreferenceStore {
  _InMemoryLocaleStore(this.savedCode);

  String? savedCode;

  @override
  Future<String?> readLanguageCode() async => savedCode;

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

class _InMemoryTextScaleStore implements TextScalePreferenceStore {
  _InMemoryTextScaleStore(this.savedKey);

  String? savedKey;

  @override
  Future<String?> readTextScaleKey() async => savedKey;

  @override
  Future<void> writeTextScaleKey(String key) async {
    savedKey = key;
  }
}

class _FakeLowRamChecker implements LowRamDeviceChecker {
  const _FakeLowRamChecker(this.lowRam);

  final bool lowRam;

  @override
  Future<bool> isLowRamDevice() async => lowRam;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  Future<
      ({
        _InMemoryLocaleStore localeStore,
        _InMemoryGlassStore glassStore,
        _InMemoryThemeStore themeStore,
        _InMemoryTextScaleStore textScaleStore,
      })> pumpApp(
    WidgetTester tester, {
    String? initialLanguageCode,
    bool? initialGlassEnabled,
    String? initialThemeKey,
    String? initialTextScaleKey,
    bool isLowRamDevice = false,
    TextScaler? textScaler,
  }) async {
    PackageInfo.setMockInitialValues(
      appName: 'Vevahar Book',
      packageName: 'com.vevahar.book',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final db = AppDatabase(NativeDatabase.memory());
    final localeStore = _InMemoryLocaleStore(initialLanguageCode);
    final glassStore = _InMemoryGlassStore(initialGlassEnabled);
    final themeStore = _InMemoryThemeStore(initialThemeKey);
    final textScaleStore = _InMemoryTextScaleStore(initialTextScaleKey);
    await tester.runAsync(() => db.customSelect('SELECT 1').get());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(db.close);
    });

    const app = VevaharBookApp();
    Widget child = app;
    if (textScaler != null) {
      child = Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: app,
        ),
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localePreferenceStoreProvider.overrideWithValue(localeStore),
          glassPreferenceStoreProvider.overrideWithValue(glassStore),
          themePreferenceStoreProvider.overrideWithValue(themeStore),
          textScalePreferenceStoreProvider.overrideWithValue(textScaleStore),
          lowRamDeviceCheckerProvider
              .overrideWithValue(_FakeLowRamChecker(isLowRamDevice)),
        ],
        child: child,
      ),
    );
    await _settle(tester);
    return (
      localeStore: localeStore,
      glassStore: glassStore,
      themeStore: themeStore,
      textScaleStore: textScaleStore,
    );
  }

  testWidgets(
      'first launch shows 3 big language buttons in Gujarati default and navigates to home tabs',
      (WidgetTester tester) async {
    final stores = await pumpApp(tester);

    expect(find.text('તમારી ભાષા પસંદ કરો'), findsOneWidget);
    expect(find.text('ગુજરાતી'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    final guButton = find.ancestor(
      of: find.text('ગુજરાતી'),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.getSize(guButton).height, greaterThanOrEqualTo(56));

    await tester.tap(find.text('English'));
    await _settle(tester);

    expect(stores.localeStore.savedCode, 'en');
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('No functions yet'), findsOneWidget);
    // At scroll offset 0, only the floating bottom navigation pill uses GlassSurface.
    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets(
      'switches tabs and manages Language, Theme, Glass, and About in Settings',
      (WidgetTester tester) async {
    final stores = await pumpApp(tester, initialLanguageCode: 'gu');

    expect(find.text('પ્રસંગો'), findsAtLeastNWidgets(1));
    expect(find.text('લોકો'), findsOneWidget);
    expect(find.text('સેટિંગ્સ'), findsOneWidget);
    expect(find.text('હજુ કોઈ પ્રસંગ નથી'), findsOneWidget);

    await tester.tap(find.text('લોકો'));
    await _settle(tester);
    expect(find.text('હજુ કોઈનું નામ ઉમેર્યું નથી'), findsOneWidget);

    await tester.tap(find.text('સેટિંગ્સ'));
    await _settle(tester);
    expect(find.text('એપની ભાષા'), findsNothing);
    expect(find.text('દેખાવ'), findsOneWidget);
    expect(find.text('લાઇટ'), findsOneWidget);
    expect(find.text('ડાર્ક'), findsOneWidget);
    expect(find.text('આપોઆપ'), findsOneWidget);
    expect(find.text('ગ્લાસ ઇફેક્ટ'), findsOneWidget);

    // Top-right language icon button switches language from any screen.
    expect(find.byType(LanguageMenuButton), findsOneWidget);
    await tester.tap(find.byType(LanguageMenuButton));
    await _settle(tester);
    await tester.tap(find.text('English').last);
    await _settle(tester);
    expect(find.text('Settings'), findsAtLeastNWidgets(1));
    await tester.tap(find.byType(LanguageMenuButton));
    await _settle(tester);
    await tester.tap(find.text('ગુજરાતી').last);
    await _settle(tester);
    expect(find.text('સેટિંગ્સ'), findsAtLeastNWidgets(1));

    // Switch theme via iOS Light/Dark visual preview cards and Automatic switch.
    await tester.tap(find.text('ડાર્ક'));
    await _settle(tester);
    expect(stores.themeStore.savedKey, 'dark');

    await tester.tap(find.text('લાઇટ'));
    await _settle(tester);
    expect(stores.themeStore.savedKey, 'light');

    await Scrollable.ensureVisible(
      tester.element(find.text('આપોઆપ')),
      alignment: 0.5,
    );
    await _settle(tester);
    await tester.tap(find.byType(Switch).first);
    await _settle(tester);
    expect(stores.themeStore.savedKey, 'system');

    // Toggle glass OFF and verify BackdropFilter disappears.
    await Scrollable.ensureVisible(
      tester.element(find.text('ગ્લાસ ઇફેક્ટ')),
      alignment: 0.5,
    );
    await _settle(tester);
    await tester.tap(find.byType(Switch).at(1));
    await _settle(tester);
    expect(stores.glassStore.saved, isFalse);
    expect(find.byType(BackdropFilter), findsNothing);

    // Scroll to the bottom of Settings so content stays clear of the floating navbar.
    await Scrollable.ensureVisible(
      tester.element(find.text('1.0.0')),
      alignment: 0.5,
    );
    await _settle(tester);
    expect(find.text('એપ વિશે'), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);

    // Switch language to Hindi via top-right LanguageMenuButton.
    await tester.tap(find.byType(LanguageMenuButton));
    await _settle(tester);
    await tester.tap(find.text('हिन्दी').last);
    await _settle(tester);

    expect(stores.localeStore.savedCode, 'hi');
    expect(find.text('समारोह'), findsOneWidget);
    expect(find.text('लोग'), findsOneWidget);
    expect(find.text('सेटिंग्स'), findsAtLeastNWidgets(1));
    expect(find.text('दिखावट'), findsOneWidget);
    expect(find.text('ग्लास इफ़ेक्ट'), findsOneWidget);
  });

  testWidgets('renders cleanly at large system font scale without overflow',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      textScaler: const TextScaler.linear(2.0),
    );

    expect(find.text('ગુજરાતી'), findsOneWidget);
    await tester.ensureVisible(find.text('ગુજરાતી'));
    await _settle(tester);
    await tester.tap(find.text('ગુજરાતી'));
    await _settle(tester);

    expect(find.text('પ્રસંગો'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('સેટિંગ્સ'));
    await _settle(tester);

    expect(find.text('દેખાવ'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -200));
    await _settle(tester);
    await tester.tap(find.byType(LanguageMenuButton));
    await _settle(tester);
    await tester.tap(find.text('English').last);
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Text size setting persists, scales text, and clamps to 2.0 at max',
      (WidgetTester tester) async {
    final stores = await pumpApp(
      tester,
      initialLanguageCode: 'en',
      textScaler: const TextScaler.linear(2.0),
    );

    await tester.tap(find.text('Settings'));
    await _settle(tester);

    expect(find.text('Text size'), findsOneWidget);
    expect(find.text('Small'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Large'), findsOneWidget);
    expect(find.text('Extra large'), findsOneWidget);

    await Scrollable.ensureVisible(
      tester.element(find.text('Extra large')),
      alignment: 0.4,
    );
    await _settle(tester);
    await tester.tap(find.text('Extra large'));
    await _settle(tester);

    expect(stores.textScaleStore.savedKey, 'extra_large');
    final scaledContext = tester.element(find.text('Text size'));
    // System scale 2.0 * 1.3 must clamp to 2.0 maximum without overflow.
    expect(MediaQuery.textScalerOf(scaledContext).scale(1.0), 2.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Text size setting applies 0.9, 1.0, 1.15, and 1.3 multipliers',
      (WidgetTester tester) async {
    final stores = await pumpApp(
      tester,
      initialLanguageCode: 'en',
      textScaler: const TextScaler.linear(1.0),
    );

    await tester.tap(find.text('Settings'));
    await _settle(tester);

    await Scrollable.ensureVisible(
      tester.element(find.text('Small')),
      alignment: 0.4,
    );
    await _settle(tester);
    await tester.tap(find.text('Small'));
    await _settle(tester);
    expect(stores.textScaleStore.savedKey, 'small');
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('Text size')))
          .scale(1.0),
      closeTo(0.9, 0.001),
    );

    await tester.tap(find.text('Large'));
    await _settle(tester);
    expect(stores.textScaleStore.savedKey, 'large');
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('Text size')))
          .scale(1.0),
      closeTo(1.15, 0.001),
    );

    await tester.tap(find.text('Extra large'));
    await _settle(tester);
    expect(stores.textScaleStore.savedKey, 'extra_large');
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('Text size')))
          .scale(1.0),
      closeTo(1.3, 0.001),
    );
  });
}
