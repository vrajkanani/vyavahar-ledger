import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vevahar_book/data/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('initializes schemaVersion 1 with expected tables and indexes', () async {
    expect(db.schemaVersion, 1);

    final rows = await db
        .customSelect(
          "SELECT type, name FROM sqlite_master WHERE type IN ('table', 'index') AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();

    expect(
      names,
      containsAll([
        'people',
        'events',
        'entries',
        'idx_people_active_name',
        'idx_events_active_date',
        'idx_entries_event_active',
        'idx_entries_person_active',
      ]),
    );
  });

  test('inserts person with UUID id, timestamps, and nullable fields', () async {
    final beforeInsert = DateTime.now().toUtc().subtract(
          const Duration(seconds: 2),
        );
    const id = '11111111-1111-4111-8111-111111111111';
    await db.into(db.people).insert(
          PeopleCompanion.insert(
            id: const Value(id),
            name: 'Rameshbhai Patel',
          ),
        );
    final afterInsert = DateTime.now().toUtc().add(
          const Duration(seconds: 2),
        );

    final person = await (db.select(db.people)..where((t) => t.id.equals(id)))
        .getSingle();

    expect(person.id, id);
    expect(person.name, 'Rameshbhai Patel');
    expect(person.village, isNull);
    expect(person.phone, isNull);
    expect(person.relation, isNull);
    expect(person.createdAt.toUtc().isAfter(beforeInsert), isTrue);
    expect(person.createdAt.toUtc().isBefore(afterInsert), isTrue);
    expect(person.updatedAt.toUtc().isAfter(beforeInsert), isTrue);
    expect(person.updatedAt.toUtc().isBefore(afterInsert), isTrue);
    expect(person.deletedAt, isNull);
  });

  test('generates a device UUID when id is omitted', () async {
    await db.into(db.people).insert(
          PeopleCompanion.insert(name: 'Kantibhai'),
        );

    final people = await db.select(db.people).get();
    expect(people, hasLength(1));
    expect(people.single.id, isNotEmpty);
    expect(people.single.id.length, 36);
  });

  test('inserts event using stable EventTypes key and EventDirection', () async {
    final eventDate = DateTime(2026, 12, 20);
    await db.into(db.events).insert(
          EventsCompanion.insert(
            id: const Value('22222222-2222-4222-8222-222222222222'),
            title: 'Family Wedding',
            type: EventTypes.wedding,
            direction: EventDirection.hosted,
            date: eventDate,
          ),
        );

    final event = await db.select(db.events).getSingle();
    expect(event.type, 'wedding');
    expect(event.direction, EventDirection.hosted);
    expect(event.place, isNull);
    expect(event.deletedAt, isNull);
  });

  test('enforces foreign keys and ON DELETE RESTRICT on entries', () async {
    await expectLater(
      () => db.into(db.entries).insert(
            EntriesCompanion.insert(
              eventId: 'missing-event',
              personId: 'missing-person',
              direction: EntryDirection.received,
              kind: EntryKind.cash,
              amount: const Value(501),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );

    await db.into(db.people).insert(
          PeopleCompanion.insert(
            id: const Value('p-1'),
            name: 'Sureshbhai',
          ),
        );
    await db.into(db.events).insert(
          EventsCompanion.insert(
            id: const Value('e-1'),
            title: 'Vastu',
            type: EventTypes.housewarming,
            direction: EventDirection.attended,
            date: DateTime(2026, 12, 20),
          ),
        );
    await db.into(db.entries).insert(
          EntriesCompanion.insert(
            eventId: 'e-1',
            personId: 'p-1',
            direction: EntryDirection.given,
            kind: EntryKind.gift,
            giftNote: const Value('Silver coin'),
          ),
        );

    final entry = await db.select(db.entries).getSingle();
    expect(entry.amount, 0);
    expect(entry.giftNote, 'Silver coin');
    expect(entry.note, isNull);

    await expectLater(
      () => (db.delete(db.people)..where((t) => t.id.equals('p-1'))).go(),
      throwsA(isA<SqliteException>()),
    );
  });

  test('enforces non-negative amount check constraint', () async {
    await db.into(db.people).insert(
          PeopleCompanion.insert(id: const Value('p-1'), name: 'Maheshbhai'),
        );
    await db.into(db.events).insert(
          EventsCompanion.insert(
            id: const Value('e-1'),
            title: 'Engagement',
            type: EventTypes.engagement,
            direction: EventDirection.hosted,
            date: DateTime(2026, 12, 20),
          ),
        );

    await expectLater(
      () => db.into(db.entries).insert(
            EntriesCompanion.insert(
              eventId: 'e-1',
              personId: 'p-1',
              direction: EntryDirection.received,
              kind: EntryKind.cash,
              amount: const Value(-1),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('computes totals from SUM queries excluding soft-deleted rows', () async {
    await db.into(db.people).insert(
          PeopleCompanion.insert(id: const Value('p-1'), name: 'Dineshbhai'),
        );
    await db.into(db.events).insert(
          EventsCompanion.insert(
            id: const Value('e-1'),
            title: 'Wedding',
            type: EventTypes.wedding,
            direction: EventDirection.hosted,
            date: DateTime(2026, 12, 20),
          ),
        );

    await db.into(db.entries).insert(
          EntriesCompanion.insert(
            id: const Value('en-1'),
            eventId: 'e-1',
            personId: 'p-1',
            direction: EntryDirection.received,
            kind: EntryKind.cash,
            amount: const Value(501),
          ),
        );
    await db.into(db.entries).insert(
          EntriesCompanion.insert(
            id: const Value('en-2'),
            eventId: 'e-1',
            personId: 'p-1',
            direction: EntryDirection.received,
            kind: EntryKind.cash,
            amount: const Value(1001),
            deletedAt: Value(DateTime.now().toUtc()),
          ),
        );

    final sumExpr = db.entries.amount.sum();
    final query = db.selectOnly(db.entries)
      ..addColumns([sumExpr])
      ..where(
        db.entries.eventId.equals('e-1') & db.entries.deletedAt.isNull(),
      );

    final total = (await query.getSingle()).read(sumExpr) ?? 0;
    expect(total, 501);
  });
}
