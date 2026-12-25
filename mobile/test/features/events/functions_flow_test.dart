import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vevahar_book/core/l10n/formatters.dart';
import 'package:vevahar_book/core/l10n/locale_controller.dart';
import 'package:vevahar_book/core/theme/text_scale_controller.dart';
import 'package:vevahar_book/core/theme/theme_controller.dart';
import 'package:vevahar_book/core/ui/app_dropdown_field.dart';
import 'package:vevahar_book/core/ui/glass_controller.dart';
import 'package:vevahar_book/data/app_database.dart';
import 'package:vevahar_book/data/repositories/entries_repository.dart';
import 'package:vevahar_book/data/repositories/events_repository.dart';
import 'package:vevahar_book/data/repositories/people_repository.dart';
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

class _FakeLowRamChecker implements LowRamDeviceChecker {
  const _FakeLowRamChecker();

  @override
  Future<bool> isLowRamDevice() async => false;
}

class _InMemoryThemeStore implements ThemePreferenceStore {
  @override
  Future<String?> readThemeKey() async => 'light';

  @override
  Future<void> writeThemeKey(String key) async {}
}

class _InMemoryTextScaleStore implements TextScalePreferenceStore {
  @override
  Future<String?> readTextScaleKey() async => 'medium';

  @override
  Future<void> writeTextScaleKey(String key) async {}
}

Future<void> _settleAsync(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  Future<AppDatabase> pumpFunctionsApp(
    WidgetTester tester, {
    String languageCode = 'en',
    Future<void> Function(AppDatabase db)? seed,
  }) async {
    PackageInfo.setMockInitialValues(
      appName: 'Vevahar Book',
      packageName: 'com.vevahar.book',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await db.customSelect('SELECT 1').get();
      if (seed != null) {
        await seed(db);
      }
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(db.close);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localePreferenceStoreProvider
              .overrideWithValue(_InMemoryLocaleStore(languageCode)),
          glassPreferenceStoreProvider
              .overrideWithValue(_InMemoryGlassStore(true)),
          themePreferenceStoreProvider
              .overrideWithValue(_InMemoryThemeStore()),
          textScalePreferenceStoreProvider
              .overrideWithValue(_InMemoryTextScaleStore()),
          lowRamDeviceCheckerProvider
              .overrideWithValue(const _FakeLowRamChecker()),
        ],
        child: const VevaharBookApp(),
      ),
    );
    await _settleAsync(tester);
    return db;
  }

  testWidgets('shows Functions empty state with big Create function button',
      (WidgetTester tester) async {
    await pumpFunctionsApp(tester, languageCode: 'gu');

    expect(find.text('હજુ કોઈ પ્રસંગ નથી'), findsOneWidget);
    final createButtonFinder = find.widgetWithText(
      FilledButton,
      'નવો પ્રસંગ ઉમેરો',
    );
    expect(createButtonFinder, findsOneWidget);
    expect(tester.getSize(createButtonFinder).height, greaterThanOrEqualTo(56));
  });

  testWidgets(
      'creates a function with type prefill, validation, and displays it in Upcoming',
      (WidgetTester tester) async {
    await pumpFunctionsApp(tester, languageCode: 'en');

    await tester.tap(find.text('Create function'));
    await _settleAsync(tester);

    // Default prefilled title matches default type 'Wedding'.
    final titleField = find.byType(TextFormField).first;
    expect(
      tester.widget<TextFormField>(titleField).controller?.text,
      'Wedding',
    );

    // Selecting another type from the custom dropdown updates the prefilled title.
    await tester.tap(find.byType(AppDropdownField<String>));
    await _settleAsync(tester);
    await tester.tap(find.text('Housewarming').last);
    await _settleAsync(tester);
    expect(
      tester.widget<TextFormField>(titleField).controller?.text,
      'Housewarming',
    );

    // Custom date picker opens with quick chips and updates the date.
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await _settleAsync(tester);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    await tester.tap(find.text('Tomorrow'));
    await _settleAsync(tester);
    await tester.tap(find.text('Select'));
    await _settleAsync(tester);

    // Clearing title shows localized validation message on Save.
    await tester.enterText(titleField, '   ');
    final saveButton = find.widgetWithText(FilledButton, 'Save');
    expect(tester.getSize(saveButton).height, greaterThanOrEqualTo(56));
    await tester.tap(saveButton);
    await _settleAsync(tester);
    expect(find.text('Please enter a function name.'), findsAtLeastNWidgets(1));

    // Scroll to optional place field clear of the bottom action bar, then save.
    final placeField = find.byType(TextFormField).last;
    await tester.ensureVisible(placeField);
    await _settleAsync(tester);
    await tester.enterText(titleField, 'Rameshbhai Vastu');
    await tester.enterText(placeField, 'Rajkot');
    await tester.tap(saveButton);
    await _settleAsync(tester);

    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Past (0)'), findsOneWidget);
    expect(find.text('Rameshbhai Vastu'), findsOneWidget);
    expect(find.textContaining('Rajkot'), findsOneWidget);
    expect(find.text('At my home'), findsOneWidget);
    expect(find.text('Cash received'), findsOneWidget);
    expect(find.text('₹0'), findsOneWidget);
    expect(find.text('0 entries'), findsOneWidget);
  });

  testWidgets(
      'shows detail summary, read-only entries, coming soon button, and blocked delete message',
      (WidgetTester tester) async {
    late String cashEntryId;
    late String giftEntryId;
    final db = await pumpFunctionsApp(
      tester,
      languageCode: 'en',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person =
            (await peopleRepo.create(name: 'Harishbhai') as PersonCreated)
                .person;
        final hosted = await eventsRepo.create(
          title: 'Home Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime.now(),
          place: 'Surat',
        );
        await eventsRepo.create(
          title: 'Old Reception',
          type: EventTypes.other,
          direction: EventDirection.attended,
          date: DateTime(2025, 1, 15),
        );
        final cashEntry = await entriesRepo.create(
          eventId: hosted.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 1501,
        );
        final giftEntry = await entriesRepo.create(
          eventId: hosted.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.gift,
          giftNote: 'Silver Coin',
        );
        cashEntryId = cashEntry.id;
        giftEntryId = giftEntry.id;
      },
    );

    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Past (1)'), findsOneWidget);
    expect(find.text('Home Wedding'), findsOneWidget);
    expect(find.textContaining('2 entries'), findsOneWidget);

    await tester.tap(find.text('Past (1)'));
    await _settleAsync(tester);
    expect(find.text('Old Reception'), findsOneWidget);

    await tester.tap(find.text('Upcoming (1)'));
    await _settleAsync(tester);
    await tester.tap(find.text('Home Wedding'));
    await _settleAsync(tester);

    expect(find.text('Cash received'), findsOneWidget);
    expect(find.text('₹1,501'), findsOneWidget);
    expect(find.text('2 entries'), findsOneWidget);
    expect(find.text('1 gift'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await _settleAsync(tester);
    expect(find.text('Harishbhai'), findsNWidgets(2));
    expect(find.text('Silver Coin'), findsOneWidget);
    expect(find.text('₹1,501'), findsAtLeastNWidgets(1));

    // Deleting event while active entries exist shows clear localized error.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await _settleAsync(tester);
    await tester.tap(find.text('Delete'));
    await _settleAsync(tester);
    expect(
      find.text(
        'Please delete the entries in this function first before deleting it.',
      ),
      findsOneWidget,
    );

    // After entries are soft-deleted, deleting event succeeds without dismissing banner.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(VevaharBookApp)),
    );
    final entriesRepo = container.read(entriesRepositoryProvider);
    await entriesRepo.softDelete(cashEntryId);
    await entriesRepo.softDelete(giftEntryId);
    await _settleAsync(tester);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await _settleAsync(tester);
    await tester.tap(find.text('Delete'));
    await _settleAsync(tester);

    expect(find.text('Home Wedding'), findsNothing);
    expect(await db.select(db.events).get(), hasLength(2));
  });

  testWidgets('formats Gujarati dates and Indian rupee numbers accurately',
      (WidgetTester tester) async {
    final now = DateTime.now();
    final eventDate = DateTime(now.year, now.month, now.day);
    await pumpFunctionsApp(
      tester,
      languageCode: 'gu',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person =
            (await peopleRepo.create(name: 'રમેશભાઈ') as PersonCreated).person;
        final event = await eventsRepo.create(
          title: 'ઘરનો પ્રસંગ',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: eventDate,
        );
        await entriesRepo.create(
          eventId: event.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 125000,
        );
      },
    );

    final expectedGujaratiDate = formatEventDate('gu', eventDate);
    final expectedRupees = formatRupees('gu', 125000);
    expect(expectedGujaratiDate, isNotEmpty);
    expect(expectedRupees, contains('1,25,000'));
    expect(find.text(expectedGujaratiDate), findsOneWidget);
    expect(find.textContaining(expectedRupees), findsOneWidget);
  });

  testWidgets(
      'edits existing function, blocks direction change with active entries, and saves edits',
      (WidgetTester tester) async {
    await pumpFunctionsApp(
      tester,
      languageCode: 'en',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person =
            (await peopleRepo.create(name: 'Sureshbhai') as PersonCreated).person;
        final event = await eventsRepo.create(
          title: 'Original Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 28),
          place: 'Surat',
        );
        await entriesRepo.create(
          eventId: event.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 1101,
        );
      },
    );

    await tester.tap(find.text('Original Wedding'));
    await _settleAsync(tester);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await _settleAsync(tester);

    expect(find.text('Edit function'), findsAtLeastNWidgets(1));
    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller?.text,
      'Original Wedding',
    );
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller?.text,
      'Surat',
    );

    // Flipping direction while active entries exist triggers blocked banner.
    await tester.tap(find.text('I attended a function'));
    await _settleAsync(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settleAsync(tester);
    expect(
      find.text(
        'Cannot switch between home and attended after entries are added.',
      ),
      findsOneWidget,
    );

    // Switch direction back, update title & place, and save successfully.
    await tester.tap(find.text('Function at my home'));
    await _settleAsync(tester);
    await tester.enterText(fields.at(0), 'Updated Wedding');
    await tester.enterText(fields.at(1), 'Vadodara');
    await _settleAsync(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settleAsync(tester);

    expect(find.text('Updated Wedding'), findsAtLeastNWidgets(1));
    expect(find.text('Vadodara'), findsOneWidget);
  });

  testWidgets(
      'opens Upcoming tab first even when empty with Past events, and swipes between Upcoming and Past',
      (WidgetTester tester) async {
    await pumpFunctionsApp(
      tester,
      languageCode: 'en',
      seed: (db) async {
        final eventsRepo = EventsRepository(db);
        await eventsRepo.create(
          title: 'Past Reception',
          type: EventTypes.other,
          direction: EventDirection.attended,
          date: DateTime(2025, 1, 15),
        );
      },
    );

    // Must open on Upcoming (0), not Past (1).
    expect(find.text('Upcoming (0)'), findsOneWidget);
    expect(find.text('Past (1)'), findsOneWidget);
    expect(find.text('No functions yet'), findsOneWidget);
    expect(find.text('Past Reception'), findsNothing);

    // Swipe right-to-left -> switches to Past tab.
    await tester.drag(find.byType(CustomScrollView), const Offset(-260, 0));
    await _settleAsync(tester);
    expect(find.text('Past Reception'), findsOneWidget);

    // Swipe left-to-right -> switches back to Upcoming tab.
    await tester.drag(find.byType(CustomScrollView), const Offset(260, 0));
    await _settleAsync(tester);
    expect(find.text('Past Reception'), findsNothing);
    expect(find.text('No functions yet'), findsOneWidget);
  });
}
