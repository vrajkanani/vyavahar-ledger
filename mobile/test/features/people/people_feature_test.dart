import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vevahar_book/core/contacts/device_contact_picker.dart';
import 'package:vevahar_book/core/l10n/formatters.dart';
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

class _FakeDeviceContactPicker implements DeviceContactPicker {
  _FakeDeviceContactPicker(this.outcome);

  DeviceContactPickOutcome outcome;
  int pickCalls = 0;

  @override
  Future<DeviceContactPickOutcome> pickContact() async {
    pickCalls++;
    return outcome;
  }

  @override
  Future<void> openAppSettings() async {}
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
  Future<AppDatabase> pumpToPeopleTab(
    WidgetTester tester, {
    String languageCode = 'en',
    TextScaler? textScaler,
    DeviceContactPicker? contactPicker,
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
          if (contactPicker != null)
            deviceContactPickerProvider.overrideWithValue(contactPicker),
        ],
        child: child,
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('People'));
    await _settle(tester);
    return db;
  }

  testWidgets(
      'shows people count in large title, row layout with/without phone & village (no relation), and searches name/village/phone',
      (WidgetTester tester) async {
    await pumpToPeopleTab(
      tester,
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        await peopleRepo.create(
          name: 'રમેશભાઈ પટેલ',
          village: 'Morbi',
          phone: '9825012345',
          relation: PersonRelations.mama,
        );
        await peopleRepo.create(
          name: 'Suresh Shah',
          village: 'Rajkot',
          relation: PersonRelations.friend,
        );
        await peopleRepo.create(
          name: 'Kiranben Mehta',
          relation: PersonRelations.kaka,
        );
      },
    );

    // Count in large title & no balance wording/chips/filters or relations in rows.
    expect(find.text('3 people'), findsOneWidget);
    expect(find.text('Mama'), findsNothing);
    expect(find.text('Friend'), findsNothing);
    expect(find.text('Kaka'), findsNothing);

    // Row height >= 56 dp and fields render selectively.
    final rameshTile = find.ancestor(
      of: find.text('રમેશભાઈ પટેલ'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(rameshTile.first).height, greaterThanOrEqualTo(56));
    expect(find.text('9825012345'), findsOneWidget);
    expect(find.text('Morbi'), findsOneWidget);
    expect(find.text('Suresh Shah'), findsOneWidget);
    expect(find.text('Rajkot'), findsOneWidget);
    expect(find.text('Kiranben Mehta'), findsOneWidget);

    // Search by Gujarati name & persists across tab switches.
    await tester.enterText(find.byType(TextField), 'રમેશ');
    await _settle(tester);
    expect(find.text('રમેશભાઈ પટેલ'), findsOneWidget);
    expect(find.text('Suresh Shah'), findsNothing);

    await tester.tap(find.text('Functions'));
    await _settle(tester);
    await tester.tap(find.text('People'));
    await _settle(tester);
    expect(find.text('રમેશભાઈ પટેલ'), findsOneWidget);

    // Search by phone digits.
    await tester.enterText(find.byType(TextField), '12345');
    await _settle(tester);
    expect(find.text('રમેશભાઈ પટેલ'), findsOneWidget);
    expect(find.text('Suresh Shah'), findsNothing);

    // Search by village (case-insensitive).
    await tester.enterText(find.byType(TextField), 'rajkot');
    await _settle(tester);
    expect(find.text('Suresh Shah'), findsOneWidget);
    expect(find.text('રમેશભાઈ પટેલ'), findsNothing);

    // Empty search -> Reset search button.
    await tester.enterText(find.byType(TextField), 'NobodyHere');
    await _settle(tester);
    expect(find.text('No people match your search'), findsOneWidget);
    await _scrollAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Reset search'),
    );
    expect(find.text('Suresh Shah'), findsOneWidget);
    expect(find.text('Kiranben Mehta'), findsOneWidget);
  });

  testWidgets(
      'adds person without duplicate and handles duplicate sheet from People tab',
      (WidgetTester tester) async {
    await pumpToPeopleTab(tester);

    expect(find.text('0 people'), findsOneWidget);
    final emptyAddBtn = find.widgetWithText(FilledButton, 'Add person');
    expect(tester.getSize(emptyAddBtn).height, greaterThanOrEqualTo(56));
    await tester.tap(emptyAddBtn);
    await _settle(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Maheshbhai');
    await tester.enterText(fields.at(1), 'Surat');
    await tester.enterText(fields.at(2), '9898012345');
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add person').last);
    await _settle(tester);

    // Navigates straight into Person History with neutral totals.
    expect(find.text('Maheshbhai'), findsAtLeastNWidgets(1));
    expect(find.text('Total received'), findsOneWidget);
    expect(find.text('Total given'), findsOneWidget);
    expect(find.text('₹0'), findsNWidgets(2));
    expect(find.text('Call'), findsOneWidget);

    // Back to People tab (shows 1 person) and trigger duplicate check by phone.
    await tester.tap(find.bySemanticsLabel('Back').last);
    await _settle(tester);
    expect(find.text('1 person'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await _settle(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Name'),
      'Mahesh New',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Phone number (optional)'),
      '9898012345',
    );
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add person').last);
    await _settle(tester);

    expect(find.text('Same person already in book?'), findsOneWidget);
    await tester.tap(find.text('No, add as new'));
    await _settle(tester);
    expect(find.text('Mahesh New'), findsAtLeastNWidgets(1));
  });

  testWidgets(
      'Person History shows neutral totals, Last received/given lines (omitting missing), gifts-only support, function picker, and blocks delete',
      (WidgetTester tester) async {
    final receivedDate = DateTime(2026, 12, 12);
    final givenDate = DateTime.now().add(const Duration(days: 5));
    final giftDate = DateTime(2025, 4, 1);

    await pumpToPeopleTab(
      tester,
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final ramesh = (await peopleRepo.create(
          name: 'Ramesh Patel',
          village: 'Morbi',
          phone: '9825012345',
          relation: PersonRelations.kaka,
        ) as PersonCreated)
            .person;
        final suresh = (await peopleRepo.create(
          name: 'Suresh Shah',
          village: 'Rajkot',
        ) as PersonCreated)
            .person;
        final kiran = (await peopleRepo.create(
          name: 'Kiranben Mehta',
          village: 'Surat',
        ) as PersonCreated)
            .person;

        final hostedPast = await eventsRepo.create(
          title: "Rahul's Wedding",
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: receivedDate,
        );
        final attendedUpcoming = await eventsRepo.create(
          title: "Suresh's Wedding",
          type: EventTypes.wedding,
          direction: EventDirection.attended,
          date: givenDate,
        );
        final hostedGiftEvent = await eventsRepo.create(
          title: 'Vastu Poojan',
          type: EventTypes.housewarming,
          direction: EventDirection.hosted,
          date: giftDate,
        );

        await entriesRepo.create(
          eventId: hostedPast.id,
          personId: ramesh.id,
          direction: EntryDirection.received,
          kind: EntryKind.cash,
          amount: 500,
        );
        await entriesRepo.create(
          eventId: attendedUpcoming.id,
          personId: ramesh.id,
          direction: EntryDirection.given,
          kind: EntryKind.cash,
          amount: 1000,
        );
        await entriesRepo.create(
          eventId: attendedUpcoming.id,
          personId: suresh.id,
          direction: EntryDirection.given,
          kind: EntryKind.cash,
          amount: 701,
        );
        await entriesRepo.create(
          eventId: hostedGiftEvent.id,
          personId: kiran.id,
          direction: EntryDirection.received,
          kind: EntryKind.gift,
          giftNote: 'Silver Coin',
        );
      },
    );

    // 1. Person with both received and given entries.
    await _scrollAndTap(tester, find.text('Ramesh Patel'));
    expect(find.text('Total received'), findsOneWidget);
    expect(find.text('Total given'), findsOneWidget);
    expect(find.text('₹500'), findsAtLeastNWidgets(1));
    expect(find.text('₹1,000'), findsAtLeastNWidgets(1));
    expect(
      find.text(
        "Last received: ₹500 · Rahul's Wedding · ${formatEventDate('en', receivedDate)}",
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        "Last given: ₹1,000 · Suresh's Wedding · ${formatEventDate('en', givenDate)}",
      ),
      findsOneWidget,
    );
    expect(find.text('Call'), findsOneWidget);

    // Timeline newest first: Suresh's Wedding (upcoming) above Rahul's Wedding.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await _settle(tester);
    final upcomingY = tester.getTopLeft(find.text("Suresh's Wedding")).dy;
    final pastY = tester.getTopLeft(find.text("Rahul's Wedding")).dy;
    expect(upcomingY, lessThan(pastY));

    // Delete blocked while active entries exist.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await _settle(tester);
    await tester.tap(find.text('Delete'));
    await _settle(tester);
    expect(
      find.text(
        'Please delete the entries for this person first before deleting them.',
      ),
      findsOneWidget,
    );

    // Add entry for this person -> Function picker (upcoming first) -> preselected Add Entry.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 320));
    await _settle(tester);
    await _scrollAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Add entry for this person'),
    );
    expect(find.text('Choose a function'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Search functions'),
      'Suresh',
    );
    await _settle(tester);
    await tester.tap(find.text("Suresh's Wedding").last);
    await _settle(tester);
    expect(find.text('Add entry'), findsAtLeastNWidgets(1));
    expect(find.text('Ramesh Patel'), findsOneWidget);

    // Back twice -> open Suresh (given-only -> Last received omitted, Call omitted).
    await tester.tap(find.bySemanticsLabel('Back').last);
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Back').last);
    await _settle(tester);

    await _scrollAndTap(tester, find.text('Suresh Shah'));
    expect(find.textContaining('Last received:'), findsNothing);
    expect(
      find.text(
        "Last given: ₹701 · Suresh's Wedding · ${formatEventDate('en', givenDate)}",
      ),
      findsOneWidget,
    );
    expect(find.text('Call'), findsNothing);

    // Back -> open Kiran (gifts only -> ₹0 totals & Last received gift note).
    await tester.tap(find.bySemanticsLabel('Back').last);
    await _settle(tester);
    await _scrollAndTap(tester, find.text('Kiranben Mehta'));
    expect(find.text('₹0'), findsNWidgets(2));
    expect(
      find.text(
        "Last received: Silver Coin · Vastu Poojan · ${formatEventDate('en', giftDate)}",
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Last given:'), findsNothing);
  });

  testWidgets(
      'renders People tab (with stacked village) and Person History cleanly at textScaler 2.0 with no overflow',
      (WidgetTester tester) async {
    await pumpToPeopleTab(
      tester,
      textScaler: const TextScaler.linear(2.0),
      seed: (db) async {
        final peopleRepo = PeopleRepository(db);
        final eventsRepo = EventsRepository(db);
        final entriesRepo = EntriesRepository(db);

        final person = (await peopleRepo.create(
          name: 'રમેશભાઈ પટેલ',
          village: 'Morbi',
          phone: '9825012345',
          relation: PersonRelations.mama,
        ) as PersonCreated)
            .person;
        final event = await eventsRepo.create(
          title: 'Home Wedding',
          type: EventTypes.wedding,
          direction: EventDirection.hosted,
          date: DateTime(2026, 12, 28),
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

    expect(tester.takeException(), isNull);
    await _scrollAndTap(tester, find.text('રમેશભાઈ પટેલ'));
    expect(find.text('Total received'), findsOneWidget);
    expect(find.text('Total given'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -240));
    await _settle(tester);
    expect(find.textContaining('Last received:'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'asks contacts permission only on tap, handles denial, and fills name/phone on add and edit person',
      (WidgetTester tester) async {
    final picker = _FakeDeviceContactPicker(
      const DeviceContactPermissionDenied(permanentlyDenied: true),
    );
    await pumpToPeopleTab(
      tester,
      contactPicker: picker,
      seed: (db) async {
        await PeopleRepository(db).create(
          name: 'Existing Ledger Name',
          village: 'Morbi',
        );
      },
    );

    // Permission / contact picker is never called on app startup.
    expect(picker.pickCalls, 0);

    // Open Add person sheet and deny permission -> banner + Settings action.
    await tester.tap(find.byType(FloatingActionButton));
    await _settle(tester);
    await tester.tap(find.byIcon(Icons.contacts_outlined));
    await _settle(tester);

    expect(picker.pickCalls, 1);
    expect(
      find.text('Contacts permission is needed to pick a phone number.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextButton, 'Settings'), findsOneWidget);

    // Grant permission & pick contact with multiple numbers -> Choose sheet fills Name + Phone.
    picker.outcome = DeviceContactPicked(
      displayName: 'Harishbhai Solanki',
      phoneNumbers: [
        normalizePickedPhoneDigits('+91 98250 12345'),
        normalizePickedPhoneDigits('098980 54321'),
      ],
    );
    await tester.tap(find.byIcon(Icons.contacts_outlined));
    await _settle(tester);
    expect(find.text('Choose phone number'), findsOneWidget);
    await tester.tap(find.text('9898054321'));
    await _settle(tester);

    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Name'))
          .controller
          ?.text,
      'Harishbhai Solanki',
    );
    expect(
      tester
          .widget<TextField>(
            find.widgetWithText(TextField, 'Phone number (optional)'),
          )
          .controller
          ?.text,
      '9898054321',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Add person').last);
    await _settle(tester);
    expect(find.text('Harishbhai Solanki'), findsAtLeastNWidgets(1));

    // Back -> open Existing Ledger Name -> Edit person -> Pick from contacts
    // keeps existing custom name and fills phone.
    await tester.tap(find.bySemanticsLabel('Back').last);
    await _settle(tester);
    await _scrollAndTap(tester, find.text('Existing Ledger Name'));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await _settle(tester);

    picker.outcome = DeviceContactPicked(
      displayName: 'Other Contact Name',
      phoneNumbers: [normalizePickedPhoneDigits('+91 98765 43210')],
    );
    await tester.tap(find.byIcon(Icons.contacts_outlined));
    await _settle(tester);

    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Name'))
          .controller
          ?.text,
      'Existing Ledger Name',
    );
    expect(
      tester
          .widget<TextField>(
            find.widgetWithText(TextField, 'Phone number (optional)'),
          )
          .controller
          ?.text,
      '9876543210',
    );
  });
}
