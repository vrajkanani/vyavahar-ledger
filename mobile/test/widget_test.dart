import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vevahar_book/core/l10n/locale_controller.dart';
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

void main() {
  Future<_InMemoryLocaleStore> pumpApp(
    WidgetTester tester, {
    String? initialLanguageCode,
    TextScaler? textScaler,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final store = _InMemoryLocaleStore(initialLanguageCode);
    addTearDown(db.close);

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
          localePreferenceStoreProvider.overrideWithValue(store),
        ],
        child: child,
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets(
      'first launch shows 3 big language buttons in Gujarati default and navigates to home tabs',
      (WidgetTester tester) async {
    final store = await pumpApp(tester);

    expect(find.text('તમારી ભાષા પસંદ કરો'), findsOneWidget);
    expect(find.text('ગુજરાતી'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    expect(tester.getSize(find.text('ગુજરાતી')).height, greaterThan(0));
    final guButton = find.ancestor(
      of: find.text('ગુજરાતી'),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.getSize(guButton).height, greaterThanOrEqualTo(56));

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(store.savedCode, 'en');
    expect(find.text('Functions'), findsAtLeastNWidgets(1));
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('No functions yet'), findsOneWidget);
  });

  testWidgets(
      'starts on home tabs with saved language, switches tabs, and changes language in Settings',
      (WidgetTester tester) async {
    final store = await pumpApp(tester, initialLanguageCode: 'gu');

    expect(find.text('પ્રસંગો'), findsAtLeastNWidgets(1));
    expect(find.text('લોકો'), findsOneWidget);
    expect(find.text('સેટિંગ્સ'), findsOneWidget);
    expect(find.text('હજુ કોઈ પ્રસંગ નથી'), findsOneWidget);

    await tester.tap(find.text('લોકો'));
    await tester.pumpAndSettle();
    expect(find.text('હજુ કોઈનું નામ ઉમેર્યું નથી'), findsOneWidget);

    await tester.tap(find.text('સેટિંગ્સ'));
    await tester.pumpAndSettle();
    expect(find.text('એપની ભાષા'), findsOneWidget);

    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();

    expect(store.savedCode, 'hi');
    expect(find.text('समारोह'), findsOneWidget);
    expect(find.text('लोग'), findsOneWidget);
    expect(find.text('सेटिंग्स'), findsAtLeastNWidgets(1));
    expect(find.text('ऐप की भाषा'), findsOneWidget);
  });

  testWidgets('renders cleanly at large system font scale without overflow',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      textScaler: const TextScaler.linear(2.0),
    );

    expect(find.text('ગુજરાતી'), findsOneWidget);
    await tester.ensureVisible(find.text('ગુજરાતી'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ગુજરાતી'));
    await tester.pumpAndSettle();

    expect(find.text('પ્રસંગો'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('સેટિંગ્સ'));
    await tester.pumpAndSettle();

    expect(find.text('એપની ભાષા'), findsOneWidget);
    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
