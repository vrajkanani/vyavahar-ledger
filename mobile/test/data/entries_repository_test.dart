import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vevahar_book/data/app_database.dart';
import 'package:vevahar_book/data/repositories/entries_repository.dart';
import 'package:vevahar_book/data/repositories/events_repository.dart';
import 'package:vevahar_book/data/repositories/people_repository.dart';
import 'package:vevahar_book/data/repositories/providers.dart';
import 'package:vevahar_book/data/repositories/repository_exceptions.dart';

void main() {
  late AppDatabase db;
  late PeopleRepository peopleRepo;
  late EventsRepository eventsRepo;
  late EntriesRepository entriesRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    peopleRepo = PeopleRepository(db);
    eventsRepo = EventsRepository(db);
    entriesRepo = EntriesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('enforces hosted->received, attended->given, cash>0, and gift rules',
      () async {
    final person =
        (await peopleRepo.create(name: 'Harishbhai') as PersonCreated).person;
    final hostedEvent = await eventsRepo.create(
      title: 'My Wedding',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20),
    );
    final attendedEvent = await eventsRepo.create(
      title: 'Friend Wedding',
      type: EventTypes.wedding,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 21),
    );

    // Hosted event cannot take 'given'
    await expectLater(
      () => entriesRepo.create(
        eventId: hostedEvent.id,
        personId: person.id,
        direction: EntryDirection.given,
        kind: EntryKind.cash,
        amount: 501,
      ),
      throwsA(isA<ValidationException>()),
    );

    // Attended event cannot take 'received'
    await expectLater(
      () => entriesRepo.create(
        eventId: attendedEvent.id,
        personId: person.id,
        direction: EntryDirection.received,
        kind: EntryKind.cash,
        amount: 501,
      ),
      throwsA(isA<ValidationException>()),
    );

    // Cash requires amount > 0
    await expectLater(
      () => entriesRepo.create(
        eventId: hostedEvent.id,
        personId: person.id,
        direction: EntryDirection.received,
        kind: EntryKind.cash,
        amount: 0,
      ),
      throwsA(isA<ValidationException>()),
    );

    // Gift requires non-empty giftNote
    await expectLater(
      () => entriesRepo.create(
        eventId: hostedEvent.id,
        personId: person.id,
        direction: EntryDirection.received,
        kind: EntryKind.gift,
        giftNote: '   ',
      ),
      throwsA(isA<ValidationException>()),
    );

    // Gift stores amount 0 even if non-zero passed and trims notes
    final gift = await entriesRepo.create(
      eventId: hostedEvent.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.gift,
      amount: 999,
      giftNote: '  Silver Coin  ',
      note: '  Blessings  ',
    );
    expect(gift.amount, 0);
    expect(gift.giftNote, 'Silver Coin');
    expect(gift.note, 'Blessings');

    // Missing event or person throws EntityNotFoundException
    await expectLater(
      () => entriesRepo.create(
        eventId: 'missing-event',
        personId: person.id,
        direction: EntryDirection.received,
        kind: EntryKind.cash,
        amount: 501,
      ),
      throwsA(isA<EntityNotFoundException>()),
    );
  });

  test('updates and soft-deletes entry with updatedAt and deletedAt', () async {
    final person =
        (await peopleRepo.create(name: 'Rajesh') as PersonCreated).person;
    final event = await eventsRepo.create(
      title: 'Housewarming',
      type: EventTypes.housewarming,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20),
    );
    final entry = await entriesRepo.create(
      eventId: event.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 501,
    );

    await (db.update(db.entries)..where((t) => t.id.equals(entry.id))).write(
      EntriesCompanion(updatedAt: Value(DateTime.utc(2020, 1, 1))),
    );

    final updated = await entriesRepo.update(
      id: entry.id,
      kind: EntryKind.cash,
      amount: 1001,
      note: '  Updated note ',
    );
    expect(updated.amount, 1001);
    expect(updated.note, 'Updated note');
    expect(updated.updatedAt.isAfter(DateTime.utc(2020, 1, 1)), isTrue);

    // Update rejects invalid gift
    await expectLater(
      () => entriesRepo.update(
        id: entry.id,
        kind: EntryKind.gift,
        giftNote: '',
      ),
      throwsA(isA<ValidationException>()),
    );

    await entriesRepo.softDelete(entry.id);
    final row = await (db.select(db.entries)
          ..where((t) => t.id.equals(entry.id)))
        .getSingle();
    expect(row.deletedAt, isNotNull);

    await expectLater(
      () => entriesRepo.softDelete(entry.id),
      throwsA(isA<EntityNotFoundException>()),
    );
  });

  test('watches event entries with person name, person entries with event title & date, ledger, and event summary',
      () async {
    final ramesh =
        (await peopleRepo.create(name: 'Rameshbhai') as PersonCreated).person;
    final suresh =
        (await peopleRepo.create(name: 'Sureshbhai') as PersonCreated).person;

    final hosted = await eventsRepo.create(
      title: 'Home Wedding',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20),
    );
    final attended = await eventsRepo.create(
      title: 'Cousin Wedding',
      type: EventTypes.wedding,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 25),
    );

    await entriesRepo.create(
      eventId: hosted.id,
      personId: ramesh.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 1101,
    );
    await entriesRepo.create(
      eventId: hosted.id,
      personId: suresh.id,
      direction: EntryDirection.received,
      kind: EntryKind.gift,
      giftNote: 'Dinner set',
    );
    final deletedHosted = await entriesRepo.create(
      eventId: hosted.id,
      personId: ramesh.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 5000,
    );
    await entriesRepo.softDelete(deletedHosted.id);

    await entriesRepo.create(
      eventId: attended.id,
      personId: ramesh.id,
      direction: EntryDirection.given,
      kind: EntryKind.cash,
      amount: 501,
    );

    final eventEntries = await entriesRepo.watchEntriesForEvent(hosted.id).first;
    expect(eventEntries, hasLength(2));
    expect(
      eventEntries.map((e) => e.personName).toSet(),
      {'Rameshbhai', 'Sureshbhai'},
    );

    final personEntries =
        await entriesRepo.watchEntriesForPerson(ramesh.id).first;
    expect(personEntries, hasLength(2));
    expect(personEntries.first.eventTitle, 'Cousin Wedding');
    expect(personEntries.first.eventDate, DateTime(2026, 12, 25));
    expect(personEntries.last.eventTitle, 'Home Wedding');

    final ledger = await entriesRepo.watchPersonLedger(ramesh.id).first;
    expect(ledger.totalReceived, 1101);
    expect(ledger.totalGiven, 501);
    expect(ledger.balance, 600);

    final summary = await entriesRepo.watchEventSummary(hosted.id).first;
    expect(summary.totalCash, 1101);
    expect(summary.entryCount, 2);
    expect(summary.giftCount, 1);
  });

  test('computes return suggestion from most recent hosted cash entry or null',
      () async {
    final person =
        (await peopleRepo.create(name: 'Kantibhai') as PersonCreated).person;

    // Null when no entries exist
    expect(await entriesRepo.getReturnSuggestion(person.id), isNull);

    // Attended cash and hosted gift should not count
    final attended = await eventsRepo.create(
      title: 'Attended',
      type: EventTypes.wedding,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 28),
    );
    await entriesRepo.create(
      eventId: attended.id,
      personId: person.id,
      direction: EntryDirection.given,
      kind: EntryKind.cash,
      amount: 2100,
    );

    final hostedGiftOnly = await eventsRepo.create(
      title: 'Hosted Gift Only',
      type: EventTypes.housewarming,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 27),
    );
    await entriesRepo.create(
      eventId: hostedGiftOnly.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.gift,
      giftNote: 'Wall clock',
    );
    expect(await entriesRepo.getReturnSuggestion(person.id), isNull);

    // Older hosted cash event vs newer hosted cash event (inserted out of order)
    final newerHosted = await eventsRepo.create(
      title: 'Newer Hosted',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20),
    );
    final newerEntry = await entriesRepo.create(
      eventId: newerHosted.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 1501,
    );

    final olderHosted = await eventsRepo.create(
      title: 'Older Hosted',
      type: EventTypes.engagement,
      direction: EventDirection.hosted,
      date: DateTime(2026, 10, 10),
    );
    await entriesRepo.create(
      eventId: olderHosted.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 501,
    );

    // Picks event with newer event date (1501)
    expect(await entriesRepo.getReturnSuggestion(person.id), 1501);

    // Soft-deleting the newer entry falls back to older hosted cash entry (501)
    await entriesRepo.softDelete(newerEntry.id);
    expect(await entriesRepo.getReturnSuggestion(person.id), 501);

    // Detail hints provide amount, event title, and date for both directions.
    final receivedHint =
        await entriesRepo.watchReturnSuggestionDetail(person.id).first;
    expect(receivedHint?.amount, 501);
    expect(receivedHint?.eventTitle, 'Older Hosted');
    expect(receivedHint?.eventDate, DateTime(2026, 10, 10));

    final givenHint = await entriesRepo.watchLastGivenCashHint(person.id).first;
    expect(givenHint?.amount, 2100);
    expect(givenHint?.eventTitle, 'Attended');
    expect(givenHint?.eventDate, DateTime(2026, 12, 28));
  });

  test('Riverpod providers wire AppDatabase and repositories cleanly', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    final people = container.read(peopleRepositoryProvider);
    final events = container.read(eventsRepositoryProvider);
    final entries = container.read(entriesRepositoryProvider);

    final person =
        (await people.create(name: 'Provider User') as PersonCreated).person;
    final event = await events.create(
      title: 'Provider Event',
      type: EventTypes.other,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20),
    );
    await entries.create(
      eventId: event.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 251,
    );

    final ledger = await entries.watchPersonLedger(person.id).first;
    expect(ledger.totalReceived, 251);
  });

  test('restore clears deletedAt, bumps updatedAt, and restores ledger and summary totals',
      () async {
    final person =
        (await peopleRepo.create(name: 'Restore User') as PersonCreated).person;
    final event = await eventsRepo.create(
      title: 'Restore Event',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20),
    );
    final created = await entriesRepo.create(
      eventId: event.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 1101,
    );

    await entriesRepo.softDelete(created.id);
    expect(
      (await entriesRepo.watchEventSummary(event.id).first).totalCash,
      0,
    );
    expect(
      (await entriesRepo.watchPersonLedger(person.id).first).totalReceived,
      0,
    );
    expect(await entriesRepo.watchEntryWithPerson(created.id).first, isNull);

    final restored = await entriesRepo.restore(created.id);
    expect(restored.deletedAt, isNull);
    expect(
      (await entriesRepo.watchEventSummary(event.id).first).totalCash,
      1101,
    );
    expect(
      (await entriesRepo.watchPersonLedger(person.id).first).totalReceived,
      1101,
    );
    final fetched = await entriesRepo.watchEntryWithPerson(created.id).first;
    expect(fetched?.person.id, person.id);
  });

  test('watchEntriesForEvent filters in SQL by name, village, gift note, amount, LIKE wildcards, Gujarati, and sorts',
      () async {
    final p1 = (await peopleRepo.create(
      name: 'bhavesh 100%',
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
      title: 'Filter Test Event',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 25),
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
      giftNote: 'Silver Thali',
    );

    // Search by name (case-insensitive)
    final byName = await entriesRepo
        .watchEntriesForEvent(event.id, searchQuery: 'AMIT')
        .first;
    expect(byName.map((e) => e.personName), ['Amit Patel']);

    // Search by village
    final byVillage = await entriesRepo
        .watchEntriesForEvent(event.id, searchQuery: 'morbi')
        .first;
    expect(byVillage.map((e) => e.personName), ['bhavesh 100%']);

    // Search by gift note
    final byGift = await entriesRepo
        .watchEntriesForEvent(event.id, searchQuery: 'thali')
        .first;
    expect(byGift.map((e) => e.personName), ['રમેશભાઈ']);

    // Search by Gujarati name
    final byGujarati = await entriesRepo
        .watchEntriesForEvent(event.id, searchQuery: 'રમે')
        .first;
    expect(byGujarati.map((e) => e.personName), ['રમેશભાઈ']);

    // Search by amount (2101 matches ₹2,101)
    final byAmount = await entriesRepo
        .watchEntriesForEvent(event.id, searchQuery: '2101')
        .first;
    expect(byAmount.map((e) => e.personName), ['Amit Patel']);

    // LIKE wildcard escaping: '%' matches only literal '%'
    final byPercent = await entriesRepo
        .watchEntriesForEvent(event.id, searchQuery: '%')
        .first;
    expect(byPercent.map((e) => e.personName), ['bhavesh 100%']);

    // Sort orders
    final nameAsc = await entriesRepo
        .watchEntriesForEvent(event.id, sortOrder: EntrySortOrder.nameAsc)
        .first;
    expect(
      nameAsc.map((e) => e.personName),
      ['Amit Patel', 'bhavesh 100%', 'રમેશભાઈ'],
    );

    final amountDesc = await entriesRepo
        .watchEntriesForEvent(event.id, sortOrder: EntrySortOrder.amountDesc)
        .first;
    expect(
      amountDesc.map((e) => e.entry.amount),
      [2101, 501, 0],
    );
  });
}
