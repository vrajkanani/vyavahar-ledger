import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vevahar_book/data/app_database.dart';
import 'package:vevahar_book/data/repositories/entries_repository.dart';
import 'package:vevahar_book/data/repositories/events_repository.dart';
import 'package:vevahar_book/data/repositories/people_repository.dart';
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

  test('trims inputs, normalizes empty optionals to null, and rejects blank name',
      () async {
    await expectLater(
      () => peopleRepo.create(name: '   '),
      throwsA(isA<ValidationException>()),
    );

    final result = await peopleRepo.create(
      name: '  Rameshbhai Patel  ',
      village: '  ',
      phone: ' 9876543210 ',
      relation: '  Mama ',
    );

    expect(result, isA<PersonCreated>());
    final person = (result as PersonCreated).person;
    expect(person.name, 'Rameshbhai Patel');
    expect(person.village, isNull);
    expect(person.phone, '9876543210');
    expect(person.relation, 'Mama');
    expect(person.deletedAt, isNull);
  });

  test('detects duplicates by phone or case-insensitive name + village',
      () async {
    final first = await peopleRepo.create(
      name: 'Ramesh Patel',
      village: 'Rajkot',
      phone: '9876543210',
    );
    expect(first, isA<PersonCreated>());
    final createdPerson = (first as PersonCreated).person;

    // Duplicate by same phone even with different name/village.
    final byPhone = await peopleRepo.create(
      name: 'Someone Else',
      village: 'Surat',
      phone: ' 9876543210 ',
    );
    expect(byPhone, isA<DuplicatePeopleFound>());
    expect(
      (byPhone as DuplicatePeopleFound).matches.map((p) => p.id),
      [createdPerson.id],
    );

    // Duplicate by case-insensitive name + village without phone.
    final byNameVillage = await peopleRepo.create(
      name: 'ramesh patel',
      village: 'RAJKOT',
    );
    expect(byNameVillage, isA<DuplicatePeopleFound>());

    // Different village with no phone is not a duplicate.
    final differentVillage = await peopleRepo.create(
      name: 'Ramesh Patel',
      village: 'Surat',
    );
    expect(differentVillage, isA<PersonCreated>());

    // Same name with null village on both detects duplicate unless overridden.
    final noVillage1 = await peopleRepo.create(name: 'Kantibhai');
    expect(noVillage1, isA<PersonCreated>());

    final noVillageDup = await peopleRepo.create(name: 'kantibhai');
    expect(noVillageDup, isA<DuplicatePeopleFound>());

    final forced = await peopleRepo.create(
      name: 'kantibhai',
      allowDuplicate: true,
    );
    expect(forced, isA<PersonCreated>());
  });

  test('updates person, bumps updatedAt, and rejects missing/deleted person',
      () async {
    final created =
        (await peopleRepo.create(name: 'Mahesh') as PersonCreated).person;

    // Backdate updatedAt so bump is observable within SQLite second precision.
    await (db.update(db.people)..where((t) => t.id.equals(created.id))).write(
      PeopleCompanion(
        updatedAt: Value(DateTime.utc(2020, 1, 1)),
      ),
    );

    final updated = await peopleRepo.update(
      id: created.id,
      name: '  Maheshbhai  ',
      village: ' Anand ',
      phone: '',
      relation: ' Kaka ',
    );

    expect(updated.name, 'Maheshbhai');
    expect(updated.village, 'Anand');
    expect(updated.phone, isNull);
    expect(updated.relation, 'Kaka');
    expect(updated.updatedAt.isAfter(DateTime.utc(2020, 1, 1)), isTrue);

    await expectLater(
      () => peopleRepo.update(id: created.id, name: '   '),
      throwsA(isA<ValidationException>()),
    );

    await expectLater(
      () => peopleRepo.update(id: 'non-existent', name: 'Test'),
      throwsA(isA<EntityNotFoundException>()),
    );
  });

  test('blocks softDelete when active entries exist, allows after entry deleted',
      () async {
    final person =
        (await peopleRepo.create(name: 'Sureshbhai') as PersonCreated).person;
    final event = await eventsRepo.create(
      title: 'Wedding',
      type: EventTypes.wedding,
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

    await expectLater(
      () => peopleRepo.softDelete(person.id),
      throwsA(
        isA<ActiveEntriesExistException>()
            .having((e) => e.activeEntryCount, 'activeEntryCount', 1),
      ),
    );

    await entriesRepo.softDelete(entry.id);
    await peopleRepo.softDelete(person.id);

    // Row still exists in SQLite with deletedAt set (never hard-deleted).
    final row = await (db.select(db.people)
          ..where((t) => t.id.equals(person.id)))
        .getSingle();
    expect(row.deletedAt, isNotNull);

    // Soft-deleted person no longer blocks duplicate creation.
    final recreated = await peopleRepo.create(name: 'Sureshbhai');
    expect(recreated, isA<PersonCreated>());

    // Deleting again throws EntityNotFoundException.
    await expectLater(
      () => peopleRepo.softDelete(person.id),
      throwsA(isA<EntityNotFoundException>()),
    );
  });

  test('watches active people sorted and searches case-insensitively with LIKE escaping and Gujarati text',
      () async {
    await peopleRepo.create(name: 'bhavesh');
    await peopleRepo.create(name: 'Amit');
    await peopleRepo.create(name: '100% Real');
    await peopleRepo.create(name: 'a_b test');
    await peopleRepo.create(name: 'રમેશભાઈ પટેલ');
    final deleted =
        (await peopleRepo.create(name: 'Deleted Person') as PersonCreated)
            .person;
    await peopleRepo.softDelete(deleted.id);

    final active = await peopleRepo.watchActivePeople().first;
    expect(
      active.map((p) => p.name),
      ['100% Real', 'a_b test', 'Amit', 'bhavesh', 'રમેશભાઈ પટેલ'],
    );

    // Case-insensitive ASCII search
    final amitResults = await peopleRepo.searchByName('AMIT').first;
    expect(amitResults.map((p) => p.name), ['Amit']);

    // Wildcard escaping: '%' only matches literal '%', not all rows
    final percentResults = await peopleRepo.searchByName('%').first;
    expect(percentResults.map((p) => p.name), ['100% Real']);

    // Wildcard escaping: '_' only matches literal '_', not arbitrary chars
    final underscoreResults = await peopleRepo.searchByName('a_b').first;
    expect(underscoreResults.map((p) => p.name), ['a_b test']);

    // Gujarati text search
    final gujaratiResults = await peopleRepo.searchByName('રમે').first;
    expect(gujaratiResults.map((p) => p.name), ['રમેશભાઈ પટેલ']);

    // Empty query returns all active people
    final allFromEmpty = await peopleRepo.searchByName('   ').first;
    expect(allFromEmpty, hasLength(5));
  });

  test('watches up to 20 active people with their most recent cash exchange in one query',
      () async {
    final eventsRepo = EventsRepository(db);
    final entriesRepo = EntriesRepository(db);

    final ramesh = (await peopleRepo.create(
      name: 'Rameshbhai',
      village: 'Morbi',
    ) as PersonCreated)
        .person;
    final suresh = (await peopleRepo.create(
      name: 'Sureshbhai',
      village: 'Rajkot',
    ) as PersonCreated)
        .person;
    await peopleRepo.create(name: 'Maheshbhai');

    final olderEvent = await eventsRepo.create(
      title: "Kiran's Engagement",
      type: EventTypes.engagement,
      direction: EventDirection.hosted,
      date: DateTime(2022, 5, 10),
    );
    final newerEvent = await eventsRepo.create(
      title: "Rahul's Wedding",
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2024, 12, 1),
    );
    final giftOnlyEvent = await eventsRepo.create(
      title: 'Housewarming',
      type: EventTypes.housewarming,
      direction: EventDirection.attended,
      date: DateTime(2025, 1, 15),
    );

    await entriesRepo.create(
      eventId: olderEvent.id,
      personId: ramesh.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 501,
    );
    await entriesRepo.create(
      eventId: newerEvent.id,
      personId: ramesh.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 2101,
    );
    // Gift entries (amount 0) must not overwrite the latest cash exchange.
    await entriesRepo.create(
      eventId: giftOnlyEvent.id,
      personId: suresh.id,
      direction: EntryDirection.given,
      kind: EntryKind.gift,
      giftNote: 'Silver Coin',
    );

    final all = await peopleRepo.watchPeopleWithLastExchange().first;
    expect(all, hasLength(3));

    final rameshRow = all.firstWhere((r) => r.person.id == ramesh.id);
    expect(rameshRow.lastExchange?.amount, 2101);
    expect(rameshRow.lastExchange?.eventTitle, "Rahul's Wedding");
    expect(rameshRow.lastExchange?.eventDate.year, 2024);

    final sureshRow = all.firstWhere((r) => r.person.id == suresh.id);
    expect(sureshRow.lastExchange, isNull);

    final filtered =
        await peopleRepo.watchPeopleWithLastExchange(query: 'ramesh').first;
    expect(filtered.map((r) => r.person.name), ['Rameshbhai']);

    // Respects limit parameter cleanly.
    final limited =
        await peopleRepo.watchPeopleWithLastExchange(limit: 2).first;
    expect(limited, hasLength(2));
  });

  test('watchActivePeople searches by name, village, and phone digits with Gujarati & LIKE escaping',
      () async {
    final ramesh = (await peopleRepo.create(
      name: 'રમેશભાઈ પટેલ',
      village: 'Morbi',
      phone: '9825012345',
      relation: PersonRelations.mama,
    ) as PersonCreated)
        .person;
    final suresh = (await peopleRepo.create(
      name: 'Suresh Shah',
      village: 'Rajkot',
      phone: '9900112233',
    ) as PersonCreated)
        .person;
    final kiran = (await peopleRepo.create(
      name: 'Kiran 100%',
      village: 'Surat',
    ) as PersonCreated)
        .person;

    final all = await peopleRepo.watchActivePeople().first;
    expect(all.map((p) => p.id).toList(), hasLength(3));

    // Gujarati name search
    expect(
      (await peopleRepo.watchActivePeople(query: 'રમેશ').first)
          .map((e) => e.id),
      [ramesh.id],
    );
    // Village search (case-insensitive)
    expect(
      (await peopleRepo.watchActivePeople(query: 'rajkot').first)
          .map((e) => e.id),
      [suresh.id],
    );
    // Phone digits search
    expect(
      (await peopleRepo.watchActivePeople(query: '12345').first)
          .map((e) => e.id),
      [ramesh.id],
    );
    expect(
      (await peopleRepo.watchActivePeople(query: '9900 11').first)
          .map((e) => e.id),
      [suresh.id],
    );
    // Escaped LIKE wildcard '%'
    expect(
      (await peopleRepo.watchActivePeople(query: '100%').first)
          .map((e) => e.id),
      [kiran.id],
    );
    // watchPersonById
    expect((await peopleRepo.watchPersonById(ramesh.id).first)?.id, ramesh.id);
    expect(await peopleRepo.watchPersonById('missing').first, isNull);
  });
}
