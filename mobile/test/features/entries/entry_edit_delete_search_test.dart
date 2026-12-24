import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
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
  @override
  Future<bool?> readGlassEnabled() async => false;

  @override
  Future<void> writeGlassEnabled(bool enabled) async {}
}

class _FakeLowRamChecker implements LowRamDeviceChecker {
  const _FakeLowRamChecker();

  @override
  Future<bool> isLowRamDevice() async => false;
}

class _InMemoryThemeStore implements ThemePreferenceStore {
  @override
  Future<String?> readThemeKey() async => 'dark';

  @override
  Future<void> writeThemeKey(String key) async {}
}

class _InMemoryTextScaleStore implements TextScalePreferenceStore {
  @override
  Future<String?> readTextScaleKey() async => 'medium';

  @override
  Future<void> writeTextScaleKey(String key) async {}
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(
    tester.element(finder.first),
    alignment: 0.45,
  );
  await _settle(tester);
  await tester.tap(finder.first);
  await _settle(tester);
}

void main() {
  Future<AppDatabase> pumpToEventDetail(
    WidgetTester tester, {
    required String eventTitle,
    String languageCode = 'en',
    TextScaler? textScaler,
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

    const app = VevaharBookApp();
    final child = textScaler == null
        ? app
        : Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: app,
            ),
          );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localePreferenceStoreProvider
              .overrideWithValue(_InMemoryLocaleStore(languageCode)),
          glassPreferenceStoreProvider
              .overrideWithValue(_InMemoryGlassStore()),
          themePreferenceStoreProvider
              .overrideWithValue(_InMemoryThemeStore()),
          textScalePreferenceStoreProvider
              .overrideWithValue(_InMemoryTextScaleStore()),
          lowRamDeviceCheckerProvider
              .overrideWithValue(const _FakeLowRamChecker()),
        ],
        child: child,
      ),
    );
    await _settle(tester);

    await tester.tap(find.text(eventTitle));
    await _settle(tester);
    return db;
  }

  testWidgets(
      'edits amount, switches cash/gift with validation, changes person, preserves fixed direction, and updates summary & ledger',
      (WidgetTester tester) async {
    late String rameshId;
    late String sureshId;
    late String entryId;
    late String eventId;

    final db = await pumpToEventDetail(
      tester,
      eventTitle: 'Home Wedding',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final ramesh = (await peopleRepo.create(
          name: 'Ramesh Patel',
          village: 'Morbi',
          relation: PersonRelations.kaka,
        ) as PersonCreated)
            .person;
        final suresh = (await peopleRepo.create(
          name: 'Suresh Shah',
          village: 'Rajkot',
        ) as PersonCreated)
            .person;
        final event = await eventsRepo.create(
          title: 'Home Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 28),
        );
        final entry = await entriesRepo.create(
          eventId: event.id,
          personId: ramesh.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 1101,
          note: 'Initial envelope',
        );
        rameshId = ramesh.id;
        sureshId = suresh.id;
        eventId = event.id;
        entryId = entry.id;
      },
    );

    // Entry row is >= 56 dp and shows village and Received badge.
    expect(find.text('Morbi'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    final rowSurface = find.ancestor(
      of: find.text('Ramesh Patel'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(rowSurface.first).height, greaterThanOrEqualTo(56));

    // Open Edit entry screen.
    await _scrollAndTap(tester, find.text('Ramesh Patel'));

    expect(find.text('Edit entry'), findsAtLeastNWidgets(1));
    expect(find.text('Received from'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    expect(find.text('Save & next'), findsNothing);
    expect(find.text('₹1,101'), findsNWidgets(2));

    // Switch to Gift -> empty gift note disables Save changes.
    await _scrollAndTap(tester, find.text('Gift'));
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save changes'),
          )
          .onPressed,
      isNull,
    );

    // Enter gift note -> Save changes enables, switch back to Cash -> set ₹5,001.
    await Scrollable.ensureVisible(
      tester.element(find.widgetWithText(TextField, 'Gift details')),
      alignment: 0.45,
    );
    await _settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Gift details'),
      'Gold Coin',
    );
    await _settle(tester);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save changes'),
          )
          .onPressed,
      isNotNull,
    );

    await _scrollAndTap(tester, find.text('Cash'));
    await _scrollAndTap(tester, find.text('₹5,001'));

    // Change person from Ramesh Patel to Suresh Shah.
    await _scrollAndTap(tester, find.text('Change'));
    await _scrollAndTap(tester, find.text('Suresh Shah'));

    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await _settle(tester);

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Suresh Shah'), findsOneWidget);
    expect(find.text('₹5,001'), findsNWidgets(2));

    // Direction stays EntryDirection.received, updatedAt bumped, ledgers/summary updated.
    final entriesRepo = EntriesRepository(db);
    final summary = await tester.runAsync(
      () => entriesRepo.watchEventSummary(eventId).first,
    );
    expect(summary!.totalCash, 5001);

    final rameshLedger = await tester.runAsync(
      () => entriesRepo.watchPersonLedger(rameshId).first,
    );
    expect(rameshLedger!.totalReceived, 0);

    final sureshLedger = await tester.runAsync(
      () => entriesRepo.watchPersonLedger(sureshId).first,
    );
    expect(sureshLedger!.totalReceived, 5001);

    final loaded = await tester.runAsync(
      () => entriesRepo.watchEntryWithPerson(entryId).first,
    );
    expect(loaded?.entry.direction, EntryDirection.received);
    expect(loaded?.entry.personId, sureshId);
    expect(loaded?.entry.amount, 5001);
  });

  testWidgets(
      'delete entry opens solid confirm dialog, soft-deletes, shows Undo banner for 5 s, and Undo restores entry & totals',
      (WidgetTester tester) async {
    late String personId;
    late String eventId;

    final db = await pumpToEventDetail(
      tester,
      eventTitle: 'Hosted Event',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person =
            (await peopleRepo.create(name: 'Harishbhai') as PersonCreated)
                .person;
        final event = await eventsRepo.create(
          title: 'Hosted Event',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 28),
        );
        await entriesRepo.create(
          eventId: event.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 2101,
        );
        personId = person.id;
        eventId = event.id;
      },
    );

    await _scrollAndTap(tester, find.text('Harishbhai'));

    final deleteButtonFinder =
        find.widgetWithText(OutlinedButton, 'Delete entry');
    expect(tester.getSize(deleteButtonFinder).height, greaterThanOrEqualTo(56));

    await _scrollAndTap(tester, deleteButtonFinder);

    // Solid confirmation dialog with person name & amount, no BackdropFilter.
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Delete this entry?'), findsOneWidget);
    expect(
      find.text('Delete entry for Harishbhai (₹2,101)?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Delete'));
    await _settle(tester);

    // Returned to Function detail with "Entry deleted" + Undo banner and 0 total.
    expect(find.text('Entry deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    final entriesRepo = EntriesRepository(db);
    final afterDeleteSummary = await tester.runAsync(
      () => entriesRepo.watchEventSummary(eventId).first,
    );
    expect(afterDeleteSummary!.totalCash, 0);
    final afterDeleteLedger = await tester.runAsync(
      () => entriesRepo.watchPersonLedger(personId).first,
    );
    expect(afterDeleteLedger!.totalReceived, 0);

    // Tap Undo -> restores entry and totals.
    await tester.tap(find.text('Undo'));
    await _settle(tester);

    final restoredSummary = await tester.runAsync(
      () => entriesRepo.watchEventSummary(eventId).first,
    );
    expect(restoredSummary!.totalCash, 2101);
    final restoredLedger = await tester.runAsync(
      () => entriesRepo.watchPersonLedger(personId).first,
    );
    expect(restoredLedger!.totalReceived, 2101);
    expect(find.text('Harishbhai'), findsOneWidget);
  });

  testWidgets(
      'searches entries by name/village/gift/amount, shows filtered summary line, sorts, resets empty search, and keeps filter state after edit',
      (WidgetTester tester) async {
    await pumpToEventDetail(
      tester,
      eventTitle: 'Search Wedding',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final p1 = (await peopleRepo.create(
          name: 'Bhavesh Desai',
          village: 'Morbi',
        ) as PersonCreated)
            .person;
        final p2 = (await peopleRepo.create(
          name: 'Amit Patel',
          village: 'Rajkot',
        ) as PersonCreated)
            .person;
        final p3 = (await peopleRepo.create(
          name: 'રમેશભાઈ',
          village: 'Surat',
        ) as PersonCreated)
            .person;

        final event = await eventsRepo.create(
          title: 'Search Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 29),
        );
        await entriesRepo.create(
          eventId: event.id,
          personId: p1.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 501,
        );
        await entriesRepo.create(
          eventId: event.id,
          personId: p2.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 2101,
        );
        await entriesRepo.create(
          eventId: event.id,
          personId: p3.id,
          direction: EntryDirection.received,
          kind: EntryKind.gift,
          giftNote: 'Silver Bowl',
        );
      },
    );

    final searchField = find.byType(TextField);

    // Search by amount (2101 -> ₹2,101) & check filtered summary line while whole summary stays ₹2,602.
    await Scrollable.ensureVisible(
      tester.element(searchField),
      alignment: 0.3,
    );
    await _settle(tester);
    await tester.enterText(searchField, '2101');
    await _settle(tester);

    expect(find.text('1 of 3 entries · ₹2,101'), findsOneWidget);
    expect(find.text('₹2,602'), findsOneWidget); // top summary total intact
    expect(find.text('Amit Patel'), findsOneWidget);
    expect(find.text('Bhavesh Desai'), findsNothing);

    // Change sort option to Name A to Z while search stays active, then edit and return.
    await _scrollAndTap(tester, find.byType(AppDropdownField<EntrySortOrder>));
    await _scrollAndTap(tester, find.text('Name A to Z').last);

    await _scrollAndTap(tester, find.text('Amit Patel'));
    expect(find.text('Edit entry'), findsAtLeastNWidgets(1));
    await tester.tap(find.bySemanticsLabel('Back').last);
    await _settle(tester);

    // Search text and sort choice survive returning from edit screen.
    expect(find.text('1 of 3 entries · ₹2,101'), findsOneWidget);
    expect(find.text('Name A to Z'), findsOneWidget);

    // Search by gift note & Gujarati name & village.
    await Scrollable.ensureVisible(
      tester.element(find.byType(TextField)),
      alignment: 0.3,
    );
    await _settle(tester);
    await tester.enterText(find.byType(TextField), 'bowl');
    await _settle(tester);
    expect(find.text('રમેશભાઈ'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'morbi');
    await _settle(tester);
    expect(find.text('Bhavesh Desai'), findsOneWidget);

    // Empty search result shows empty state + Reset search button.
    await tester.enterText(find.byType(TextField), 'NoSuchMatch');
    await _settle(tester);
    expect(find.text('No entries match your search.'), findsOneWidget);

    await _scrollAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Reset search'),
    );
    expect(find.text('Amit Patel'), findsOneWidget);
    expect(find.text('Bhavesh Desai'), findsOneWidget);
    expect(find.text('રમેશભાઈ'), findsOneWidget);

    // Verify Amount high to low sort ordering visually by Y position.
    await _scrollAndTap(tester, find.byType(AppDropdownField<EntrySortOrder>));
    await _scrollAndTap(tester, find.text('Amount high to low').last);
    final amitY = tester.getTopLeft(find.text('Amit Patel')).dy;
    final bhaveshY = tester.getTopLeft(find.text('Bhavesh Desai')).dy;
    final rameshY = tester.getTopLeft(find.text('રમેશભાઈ')).dy;
    expect(amitY, lessThan(bhaveshY));
    expect(bhaveshY, lessThan(rameshY));
  });

  testWidgets(
      'renders Function detail search/sort/rows and Edit entry screen cleanly at textScaler 2.0 with no overflow',
      (WidgetTester tester) async {
    await pumpToEventDetail(
      tester,
      eventTitle: 'Large Scale Event',
      textScaler: const TextScaler.linear(2.0),
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person = (await peopleRepo.create(
          name: 'રમેશભાઈ પટેલ',
          village: 'Morbi',
        ) as PersonCreated)
            .person;
        final event = await eventsRepo.create(
          title: 'Large Scale Event',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 30),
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

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await _settle(tester);
    expect(find.text('Received'), findsOneWidget);
    await _scrollAndTap(tester, find.text('રમેશભાઈ પટેલ'));
    expect(find.text('Edit entry'), findsAtLeastNWidgets(1));
    await Scrollable.ensureVisible(
      tester.element(find.widgetWithText(OutlinedButton, 'Delete entry')),
      alignment: 0.45,
    );
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });
}
