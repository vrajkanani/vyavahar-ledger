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
  late EventsRepository eventsRepo;
  late PeopleRepository peopleRepo;
  late EntriesRepository entriesRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    eventsRepo = EventsRepository(db);
    peopleRepo = PeopleRepository(db);
    entriesRepo = EntriesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('validates title and EventTypes, trims text, and normalizes date to local midnight',
      () async {
    await expectLater(
      () => eventsRepo.create(
        title: '   ',
        type: EventTypes.wedding,
        direction: EventDirection.hosted,
        date: DateTime(2026, 12, 20),
      ),
      throwsA(isA<ValidationException>()),
    );

    await expectLater(
      () => eventsRepo.create(
        title: 'My Event',
        type: 'Wedding',
        direction: EventDirection.hosted,
        date: DateTime(2026, 12, 20),
      ),
      throwsA(isA<ValidationException>()),
    );

    final event = await eventsRepo.create(
      title: '  Kiran Wedding  ',
      type: ' ${EventTypes.wedding} ',
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 25, 18, 45, 30),
      place: '  ',
    );

    expect(event.title, 'Kiran Wedding');
    expect(event.type, EventTypes.wedding);
    expect(event.place, isNull);
    expect(event.date, DateTime(2026, 12, 25));
    expect(event.date.isUtc, isFalse);
    expect(event.date.hour, 0);
    expect(event.date.minute, 0);
    expect(event.date.second, 0);
  });

  test('updates event, bumps updatedAt, and blocks direction flip when active entries exist',
      () async {
    final event = await eventsRepo.create(
      title: 'Vastu',
      type: EventTypes.housewarming,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20, 9, 30),
      place: 'Surat',
    );

    await (db.update(db.events)..where((t) => t.id.equals(event.id))).write(
      EventsCompanion(updatedAt: Value(DateTime.utc(2020, 1, 1))),
    );

    final updated = await eventsRepo.update(
      id: event.id,
      title: '  New Home Vastu ',
      type: EventTypes.housewarming,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 22, 21, 0),
      place: '  Navsari ',
    );

    expect(updated.title, 'New Home Vastu');
    expect(updated.place, 'Navsari');
    expect(updated.date, DateTime(2026, 12, 22));
    expect(updated.updatedAt.isAfter(DateTime.utc(2020, 1, 1)), isTrue);

    final person =
        (await peopleRepo.create(name: 'Nitinbhai') as PersonCreated).person;
    final entry = await entriesRepo.create(
      eventId: event.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 1001,
    );

    await expectLater(
      () => eventsRepo.update(
        id: event.id,
        title: 'New Home Vastu',
        type: EventTypes.housewarming,
        direction: EventDirection.attended,
        date: DateTime(2026, 12, 22),
      ),
      throwsA(isA<ValidationException>()),
    );

    // Once entry is soft-deleted, direction can be updated.
    await entriesRepo.softDelete(entry.id);
    final flipped = await eventsRepo.update(
      id: event.id,
      title: 'New Home Vastu',
      type: EventTypes.housewarming,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 22),
    );
    expect(flipped.direction, EventDirection.attended);
  });

  test('blocks softDelete when active entries exist and soft-deletes once cleared',
      () async {
    final event = await eventsRepo.create(
      title: 'Engagement',
      type: EventTypes.engagement,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 20),
    );
    final person =
        (await peopleRepo.create(name: 'Jignesh') as PersonCreated).person;
    final entry = await entriesRepo.create(
      eventId: event.id,
      personId: person.id,
      direction: EntryDirection.given,
      kind: EntryKind.cash,
      amount: 501,
    );

    await expectLater(
      () => eventsRepo.softDelete(event.id),
      throwsA(
        isA<ActiveEntriesExistException>()
            .having((e) => e.activeEntryCount, 'activeEntryCount', 1),
      ),
    );

    await entriesRepo.softDelete(entry.id);
    await eventsRepo.softDelete(event.id);

    final row = await (db.select(db.events)
          ..where((t) => t.id.equals(event.id)))
        .getSingle();
    expect(row.deletedAt, isNotNull);

    await expectLater(
      () => eventsRepo.softDelete(event.id),
      throwsA(isA<EntityNotFoundException>()),
    );
  });

  test('watches upcoming events ascending and all events descending', () async {
    await eventsRepo.create(
      title: 'Past Event',
      type: EventTypes.other,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 10, 14, 0),
    );
    await eventsRepo.create(
      title: 'Today Event',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 20, 23, 0),
    );
    await eventsRepo.create(
      title: 'Future Event',
      type: EventTypes.engagement,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 30, 8, 0),
    );
    final deleted = await eventsRepo.create(
      title: 'Deleted Event',
      type: EventTypes.other,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 25),
    );
    await eventsRepo.softDelete(deleted.id);

    final upcoming = await eventsRepo
        .watchUpcomingEvents(fromDate: DateTime(2026, 12, 20, 15, 0))
        .first;
    expect(upcoming.map((e) => e.title), ['Today Event', 'Future Event']);

    final all = await eventsRepo.watchAllEvents().first;
    expect(
      all.map((e) => e.title),
      ['Future Event', 'Today Event', 'Past Event'],
    );
  });

  test('watches upcoming and past events with grouped cash and entry summaries',
      () async {
    final person =
        (await peopleRepo.create(name: 'Rameshbhai') as PersonCreated).person;

    final pastHosted = await eventsRepo.create(
      title: 'Past Hosted',
      type: EventTypes.wedding,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 10),
    );
    final upcomingHosted = await eventsRepo.create(
      title: 'Upcoming Hosted',
      type: EventTypes.housewarming,
      direction: EventDirection.hosted,
      date: DateTime(2026, 12, 22),
    );
    final upcomingNoEntries = await eventsRepo.create(
      title: 'Upcoming Empty',
      type: EventTypes.engagement,
      direction: EventDirection.attended,
      date: DateTime(2026, 12, 25),
    );

    await entriesRepo.create(
      eventId: pastHosted.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 501,
    );
    await entriesRepo.create(
      eventId: pastHosted.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.gift,
      giftNote: 'Silver coin',
    );
    final deletedEntry = await entriesRepo.create(
      eventId: upcomingHosted.id,
      personId: person.id,
      direction: EntryDirection.received,
      kind: EntryKind.cash,
      amount: 999,
    );
    await entriesRepo.softDelete(deletedEntry.id);

    final referenceDay = DateTime(2026, 12, 20);
    final upcoming = await eventsRepo
        .watchUpcomingEventsWithSummary(fromDate: referenceDay)
        .first;
    expect(
      upcoming.map((s) => (s.event.id, s.totalCash, s.entryCount)),
      [
        (upcomingHosted.id, 0, 0),
        (upcomingNoEntries.id, 0, 0),
      ],
    );

    final past = await eventsRepo
        .watchPastEventsWithSummary(beforeDate: referenceDay)
        .first;
    expect(
      past.map((s) => (s.event.id, s.totalCash, s.entryCount)),
      [(pastHosted.id, 501, 2)],
    );

    final watched = await eventsRepo.watchEventById(pastHosted.id).first;
    expect(watched?.title, 'Past Hosted');
  });
}
