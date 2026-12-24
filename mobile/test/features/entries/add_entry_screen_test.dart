import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vevahar_book/core/l10n/locale_controller.dart';
import 'package:vevahar_book/core/theme/text_scale_controller.dart';
import 'package:vevahar_book/core/theme/theme_controller.dart';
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
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  for (var i = 0; i < 4; i++) {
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
  Future<AppDatabase> pumpAppToEvent(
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
    await tester.tap(find.widgetWithText(FilledButton, 'Add entry'));
    await _settle(tester);
    return db;
  }

  testWidgets(
      'selects existing person, enforces keypad & cash > 0, and saves received cash entry',
      (WidgetTester tester) async {
    late String eventId;
    final db = await pumpAppToEvent(
      tester,
      eventTitle: 'Home Wedding',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person = (await peopleRepo.create(
          name: 'Rameshbhai Patel',
          village: 'Morbi',
        ) as PersonCreated)
            .person;
        final pastHosted = await eventsRepo.create(
          title: "Rahul's Wedding",
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2022, 11, 20),
        );
        await entriesRepo.create(
          eventId: pastHosted.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 2101,
        );

        final homeEvent = await eventsRepo.create(
          title: 'Home Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 28),
        );
        eventId = homeEvent.id;
      },
    );

    // Direction comes from hosted event ("Received from").
    expect(find.text('Received from'), findsOneWidget);

    // Search shows matching person + last exchange line.
    await tester.enterText(
      find.byType(TextField).first,
      'Rameshbhai',
    );
    await _settle(tester);
    expect(find.text('Rameshbhai Patel'), findsOneWidget);
    expect(
      find.textContaining("Last: ₹2,101 · Rahul's Wedding · 2022"),
      findsOneWidget,
    );

    // Select person collapses results into selected card.
    await tester.tap(find.text('Rameshbhai Patel'));
    await _settle(tester);
    expect(find.text('Change'), findsOneWidget);

    // Save disabled when amount is 0.
    FilledButton saveAndNextBtn() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save & next'));
    OutlinedButton saveBtn() =>
        tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Save'));
    expect(saveBtn().onPressed, isNull);
    expect(saveAndNextBtn().onPressed, isNull);

    // Keypad ignores leading zeros, respects 8-digit cap, and long-press clears.
    await _scrollAndTap(tester, find.text('0'));
    expect(find.text('₹0'), findsOneWidget);

    await _scrollAndTap(tester, find.text('2'));
    await _scrollAndTap(tester, find.text('5'));
    await _scrollAndTap(tester, find.text('00'));
    expect(find.text('₹2,500'), findsOneWidget);

    // Long press backspace clears to ₹0.
    await Scrollable.ensureVisible(
      tester.element(find.byIcon(Icons.backspace_outlined)),
      alignment: 0.45,
    );
    await _settle(tester);
    await tester.longPress(find.byIcon(Icons.backspace_outlined));
    await _settle(tester);
    expect(find.text('₹0'), findsOneWidget);

    // Enforces maximum 8 digits.
    for (var i = 0; i < 5; i++) {
      await _scrollAndTap(tester, find.text('00'));
    }
    // Wait: starts from 0 -> test with non-zero leading digits up to 8 digits.
    await _scrollAndTap(tester, find.text('9'));
    for (var i = 0; i < 9; i++) {
      await _scrollAndTap(tester, find.text('1'));
    }
    expect(find.text('₹9,11,11,111'), findsOneWidget);
    await tester.longPress(find.byIcon(Icons.backspace_outlined));
    await _settle(tester);
    expect(find.text('₹0'), findsOneWidget);

    // Quick chip sets ₹1,101 and enables Save.
    await _scrollAndTap(tester, find.text('₹1,101'));
    expect(saveBtn().onPressed, isNotNull);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Save'));
    await _settle(tester);

    // Returned to Function detail with Saved banner & updated summary/entries.
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Home Wedding'), findsAtLeastNWidgets(1));
    expect(find.text('Rameshbhai Patel'), findsOneWidget);
    expect(find.text('₹1,101'), findsNWidgets(2));

    final rows = await (db.select(db.entries)
          ..where((t) => t.eventId.equals(eventId)))
        .get();
    expect(rows, hasLength(1));
    expect(rows.single.direction, EntryDirection.received);
    expect(rows.single.amount, 1101);
  });

  testWidgets(
      'adds new person, handles duplicate sheet (same person & add as new), and updates relation on save',
      (WidgetTester tester) async {
    final db = await pumpAppToEvent(
      tester,
      eventTitle: 'Guest Wedding',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);

        await peopleRepo.create(
          name: 'Kantibhai',
          village: 'Surat',
          phone: '9876543210',
          relation: PersonRelations.kaka,
        );
        await eventsRepo.create(
          title: 'Guest Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.attended,
          date: DateTime(2026, 12, 29),
        );
      },
    );

    // Attended function shows "Given to".
    expect(find.text('Given to'), findsOneWidget);

    // Search for a name with no exact match -> opens inline panel.
    await tester.enterText(find.byType(TextField).first, 'Kantibhai New');
    await _settle(tester);
    await tester.tap(find.text('+ Add "Kantibhai New" as new person'));
    await _settle(tester);

    // Enter same phone to trigger duplicate sheet.
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(2), 'Surat');
    await tester.enterText(inputs.at(3), '9876543210');
    await _settle(tester);

    await _scrollAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Add person'),
    );

    expect(find.text('Same person already in book?'), findsOneWidget);
    // Test "No, add as new" retries with allowDuplicate: true.
    await tester.tap(find.widgetWithText(FilledButton, 'No, add as new'));
    await _settle(tester);
    expect(find.text('Kantibhai New'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);

    // Also verify selecting "Yes, same person" works when duplicate triggers.
    await _scrollAndTap(tester, find.text('Change'));
    await Scrollable.ensureVisible(
      tester.element(find.byType(TextField).first),
      alignment: 0.45,
    );
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Another Name');
    await _settle(tester);
    await _scrollAndTap(
      tester,
      find.text('+ Add "Another Name" as new person'),
    );
    await tester.enterText(find.byType(TextField).at(3), '9876543210');
    await _settle(tester);
    await _scrollAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Add person'),
    );
    await tester.tap(find.text('Yes, same person').first);
    await _settle(tester);
    expect(find.text('Kantibhai'), findsOneWidget);

    // Change relation chip from Kaka to Mama, set ₹501, and save.
    await _scrollAndTap(tester, find.text('Mama'));
    await _scrollAndTap(tester, find.text('₹501'));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Save'));
    await _settle(tester);

    final people = await db.select(db.people).get();
    final kantibhai = people.firstWhere((p) => p.name == 'Kantibhai');
    expect(kantibhai.relation, PersonRelations.mama);

    final entries = await db.select(db.entries).get();
    expect(entries.single.direction, EntryDirection.given);
    expect(entries.single.amount, 501);
  });

  testWidgets(
      'shows return suggestion on attended, given hint on hosted, validates gift note, Save & next resets and Undo soft-deletes',
      (WidgetTester tester) async {
    late String attendedEventId;
    final db = await pumpAppToEvent(
      tester,
      eventTitle: 'Attended Now',
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person = (await peopleRepo.create(
          name: 'Ramesh',
          village: 'Rajkot',
        ) as PersonCreated)
            .person;
        final pastHosted = await eventsRepo.create(
          title: "Rahul's Wedding",
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2022, 11, 20),
        );
        await entriesRepo.create(
          eventId: pastHosted.id,
          personId: person.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 2100,
        );

        final pastAttended = await eventsRepo.create(
          title: "Suresh's Wedding",
          type: EventTypes.wedding,
          direction: EventDirection.attended,
          date: DateTime(2024, 5, 10),
        );
        await entriesRepo.create(
          eventId: pastAttended.id,
          personId: person.id,
          direction: EntryDirection.given,
          kind: EntryKind.cash,
          amount: 1101,
        );

        final attendedNow = await eventsRepo.create(
          title: 'Attended Now',
          type: EventTypes.wedding,
          direction: EventDirection.attended,
          date: DateTime(2026, 12, 30),
        );
        attendedEventId = attendedNow.id;
      },
    );

    await tester.tap(find.text('Ramesh'));
    await _settle(tester);

    // Attended return suggestion banner + "Use ₹2,100".
    expect(
      find.text(
        "Ramesh gave you ₹2,100 at Rahul's Wedding (2022). Give ₹2,100 or more?",
      ),
      findsOneWidget,
    );
    await _scrollAndTap(tester, find.text('Use ₹2,100'));
    expect(find.text('₹2,100'), findsOneWidget);

    // Switch to Gift -> requires note before saving; amount saved as 0.
    await _scrollAndTap(tester, find.text('Gift'));

    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Save & next'),
          )
          .onPressed,
      isNull,
    );

    await Scrollable.ensureVisible(
      tester.element(find.widgetWithText(TextField, 'Gift details')),
      alignment: 0.45,
    );
    await _settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Gift details'),
      'Silver Coin',
    );
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Save & next'));
    await _settle(tester);

    // Banner with Undo for 5 s, form cleared, and Gift saved with amount 0.
    expect(find.text('Saved: Ramesh Silver Coin'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Change'), findsNothing);

    final activeBeforeUndo = await (db.select(db.entries)
          ..where((t) =>
              t.eventId.equals(attendedEventId) & t.deletedAt.isNull()))
        .get();
    expect(activeBeforeUndo, hasLength(1));
    expect(activeBeforeUndo.single.kind, EntryKind.gift);
    expect(activeBeforeUndo.single.amount, 0);
    expect(activeBeforeUndo.single.giftNote, 'Silver Coin');

    // Tap Undo -> soft-deletes entry.
    await tester.tap(find.text('Undo'));
    await _settle(tester);

    final activeAfterUndo = await (db.select(db.entries)
          ..where((t) =>
              t.eventId.equals(attendedEventId) & t.deletedAt.isNull()))
        .get();
    expect(activeAfterUndo, isEmpty);
  });

  testWidgets(
      'shows informational given hint on hosted event and renders without overflow at textScaler 2.0',
      (WidgetTester tester) async {
    await pumpAppToEvent(
      tester,
      eventTitle: 'Hosted Now',
      textScaler: const TextScaler.linear(2.0),
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person = (await peopleRepo.create(name: 'Ramesh') as PersonCreated)
            .person;
        final pastAttended = await eventsRepo.create(
          title: "Suresh's Wedding",
          type: EventTypes.wedding,
          direction: EventDirection.attended,
          date: DateTime(2024, 5, 10),
        );
        await entriesRepo.create(
          eventId: pastAttended.id,
          personId: person.id,
          direction: EntryDirection.given,
          kind: EntryKind.cash,
          amount: 1101,
        );
        await eventsRepo.create(
          title: 'Hosted Now',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 31),
        );
      },
    );

    await _scrollAndTap(tester, find.text('Ramesh'));

    expect(
      find.text("You gave Ramesh ₹1,101 at Suresh's Wedding (2024)."),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
