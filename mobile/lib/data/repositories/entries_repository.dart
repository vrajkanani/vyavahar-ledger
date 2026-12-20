import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_columns.dart';
import 'repository_exceptions.dart';
import 'repository_helpers.dart';

/// Entry paired with the associated person's name for event detail views.
class EventEntryWithPerson {
  const EventEntryWithPerson({
    required this.entry,
    required this.personName,
  });

  final Entry entry;
  final String personName;
}

/// Entry paired with the associated event's title and date for person views.
class PersonEntryWithEvent {
  const PersonEntryWithEvent({
    required this.entry,
    required this.eventTitle,
    required this.eventDate,
  });

  final Entry entry;
  final String eventTitle;
  final DateTime eventDate;
}

/// Aggregated cash totals (in integer rupees) for a person across active rows.
class PersonLedger {
  const PersonLedger({
    required this.totalReceived,
    required this.totalGiven,
  });

  final int totalReceived;
  final int totalGiven;

  int get balance => totalReceived - totalGiven;
}

/// Aggregated cash and count summary for an event across active entries.
class EventSummary {
  const EventSummary({
    required this.totalCash,
    required this.entryCount,
    required this.giftCount,
  });

  final int totalCash;
  final int entryCount;
  final int giftCount;
}

/// Repository for creating, updating, soft-deleting, and querying [Entry] rows.
class EntriesRepository {
  EntriesRepository(this._db);

  final AppDatabase _db;

  /// Creates an entry linking an active [eventId] and [personId].
  ///
  /// Enforces:
  /// - hosted event -> [EntryDirection.received]; attended event -> [EntryDirection.given]
  /// - cash entries require `amount > 0`
  /// - gift entries store `amount = 0` and require a non-empty `giftNote`
  Future<Entry> create({
    required String eventId,
    required String personId,
    required EntryDirection direction,
    required EntryKind kind,
    int amount = 0,
    String? giftNote,
    String? note,
  }) async {
    return _db.transaction(() async {
      final validated = await _validateEntryInput(
        eventId: eventId,
        personId: personId,
        direction: direction,
        kind: kind,
        amount: amount,
        giftNote: giftNote,
        note: note,
      );

      final id = generateRowId();
      final now = utcNow();
      await _db.into(_db.entries).insert(
            EntriesCompanion.insert(
              id: Value(id),
              eventId: eventId,
              personId: personId,
              direction: direction,
              kind: kind,
              amount: Value(validated.amount),
              giftNote: Value(validated.giftNote),
              note: Value(validated.note),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      return _getActiveById(id);
    });
  }

  /// Updates an active entry and bumps `updatedAt` (UTC), enforcing all entry
  /// domain rules.
  Future<Entry> update({
    required String id,
    String? eventId,
    String? personId,
    EntryDirection? direction,
    required EntryKind kind,
    int amount = 0,
    String? giftNote,
    String? note,
  }) async {
    return _db.transaction(() async {
      final existing = await _getActiveById(id);
      final targetEventId = eventId ?? existing.eventId;
      final targetPersonId = personId ?? existing.personId;
      final targetDirection = direction ?? existing.direction;

      final validated = await _validateEntryInput(
        eventId: targetEventId,
        personId: targetPersonId,
        direction: targetDirection,
        kind: kind,
        amount: amount,
        giftNote: giftNote,
        note: note,
      );

      final now = utcNow();
      await (_db.update(_db.entries)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(
        EntriesCompanion(
          eventId: Value(targetEventId),
          personId: Value(targetPersonId),
          direction: Value(targetDirection),
          kind: Value(kind),
          amount: Value(validated.amount),
          giftNote: Value(validated.giftNote),
          note: Value(validated.note),
          updatedAt: Value(now),
        ),
      );

      return _getActiveById(id);
    });
  }

  /// Soft-deletes an active entry by setting `deletedAt` and `updatedAt` (UTC).
  Future<void> softDelete(String id) async {
    await _db.transaction(() async {
      await _getActiveById(id);
      final now = utcNow();
      await (_db.update(_db.entries)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(
        EntriesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Watches active entries for [eventId] joined with each person's name.
  Stream<List<EventEntryWithPerson>> watchEntriesForEvent(String eventId) {
    final query = _db.select(_db.entries).join([
      innerJoin(_db.people, _db.people.id.equalsExp(_db.entries.personId)),
    ])
      ..where(
        _db.entries.eventId.equals(eventId) &
            _db.entries.deletedAt.isNull() &
            _db.people.deletedAt.isNull(),
      )
      ..orderBy([
        OrderingTerm.desc(_db.entries.createdAt),
        OrderingTerm.desc(_db.entries.id),
      ]);

    return query.watch().map(
          (rows) => rows
              .map(
                (row) => EventEntryWithPerson(
                  entry: row.readTable(_db.entries),
                  personName: row.readTable(_db.people).name,
                ),
              )
              .toList(),
        );
  }

  /// Watches active entries for [personId] joined with each event's title
  /// and date.
  Stream<List<PersonEntryWithEvent>> watchEntriesForPerson(String personId) {
    final query = _db.select(_db.entries).join([
      innerJoin(_db.events, _db.events.id.equalsExp(_db.entries.eventId)),
    ])
      ..where(
        _db.entries.personId.equals(personId) &
            _db.entries.deletedAt.isNull() &
            _db.events.deletedAt.isNull(),
      )
      ..orderBy([
        OrderingTerm.desc(_db.events.date),
        OrderingTerm.desc(_db.entries.createdAt),
        OrderingTerm.desc(_db.entries.id),
      ]);

    return query.watch().map(
          (rows) => rows
              .map(
                (row) {
                  final event = row.readTable(_db.events);
                  return PersonEntryWithEvent(
                    entry: row.readTable(_db.entries),
                    eventTitle: event.title,
                    eventDate: event.date,
                  );
                },
              )
              .toList(),
        );
  }

  /// Watches a person's received, given, and net balance totals using SQL
  /// `SUM` queries over active rows only.
  Stream<PersonLedger> watchPersonLedger(String personId) {
    final receivedExpr = _sumAmountWhere(
      _db.entries.direction.equalsValue(EntryDirection.received),
    );
    final givenExpr = _sumAmountWhere(
      _db.entries.direction.equalsValue(EntryDirection.given),
    );

    final query = _db.selectOnly(_db.entries)
      ..addColumns([receivedExpr, givenExpr])
      ..where(
        _db.entries.personId.equals(personId) & _db.entries.deletedAt.isNull(),
      );

    return query.watchSingle().map(
          (row) => PersonLedger(
            totalReceived: row.read(receivedExpr) ?? 0,
            totalGiven: row.read(givenExpr) ?? 0,
          ),
        );
  }

  /// Watches an event's total cash, entry count, and gift count over active
  /// rows only.
  Stream<EventSummary> watchEventSummary(String eventId) {
    final cashExpr = _sumAmountWhere(
      _db.entries.kind.equalsValue(EntryKind.cash),
    );
    final entryCountExpr = _db.entries.id.count();
    final giftCountExpr = CaseWhenExpression<int>(
      cases: [
        CaseWhen(
          _db.entries.kind.equalsValue(EntryKind.gift),
          then: const Constant(1),
        ),
      ],
      orElse: const Constant(0),
    ).sum();

    final query = _db.selectOnly(_db.entries)
      ..addColumns([cashExpr, entryCountExpr, giftCountExpr])
      ..where(
        _db.entries.eventId.equals(eventId) & _db.entries.deletedAt.isNull(),
      );

    return query.watchSingle().map(
          (row) => EventSummary(
            totalCash: row.read(cashExpr) ?? 0,
            entryCount: row.read(entryCountExpr) ?? 0,
            giftCount: row.read(giftCountExpr) ?? 0,
          ),
        );
  }

  /// Returns the most recent cash amount (in rupees) that [personId] gave at
  /// a hosted event, or `null` if none exists.
  Future<int?> getReturnSuggestion(String personId) async {
    final row = await _returnSuggestionQuery(personId).getSingleOrNull();
    return row?.readTable(_db.entries).amount;
  }

  /// Watches the return suggestion for [personId].
  Stream<int?> watchReturnSuggestion(String personId) {
    return _returnSuggestionQuery(personId)
        .watchSingleOrNull()
        .map((row) => row?.readTable(_db.entries).amount);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _returnSuggestionQuery(
    String personId,
  ) {
    return _db.select(_db.entries).join([
      innerJoin(_db.events, _db.events.id.equalsExp(_db.entries.eventId)),
    ])
      ..where(
        _db.entries.personId.equals(personId) &
            _db.entries.deletedAt.isNull() &
            _db.events.deletedAt.isNull() &
            _db.events.direction.equalsValue(EventDirection.hosted) &
            _db.entries.direction.equalsValue(EntryDirection.received) &
            _db.entries.kind.equalsValue(EntryKind.cash) &
            _db.entries.amount.isBiggerThanValue(0),
      )
      ..orderBy([
        OrderingTerm.desc(_db.events.date),
        OrderingTerm.desc(_db.entries.createdAt),
        OrderingTerm.desc(_db.entries.id),
      ])
      ..limit(1);
  }

  Expression<int> _sumAmountWhere(Expression<bool> condition) {
    return CaseWhenExpression<int>(
      cases: [CaseWhen(condition, then: _db.entries.amount)],
      orElse: const Constant(0),
    ).sum();
  }

  Future<Entry> _getActiveById(String id) async {
    final entry = await (_db.select(_db.entries)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (entry == null) {
      throw const EntityNotFoundException('Entry not found.');
    }
    return entry;
  }

  Future<({int amount, String? giftNote, String? note})> _validateEntryInput({
    required String eventId,
    required String personId,
    required EntryDirection direction,
    required EntryKind kind,
    required int amount,
    required String? giftNote,
    required String? note,
  }) async {
    final event = await (_db.select(_db.events)
          ..where((t) => t.id.equals(eventId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (event == null) {
      throw const EntityNotFoundException('Event not found.');
    }

    final person = await (_db.select(_db.people)
          ..where((t) => t.id.equals(personId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (person == null) {
      throw const EntityNotFoundException('Person not found.');
    }

    final expectedDirection = switch (event.direction) {
      EventDirection.hosted => EntryDirection.received,
      EventDirection.attended => EntryDirection.given,
    };
    if (direction != expectedDirection) {
      throw ValidationException(
        'Entries for ${event.direction.name} events must be '
        '${expectedDirection.name}.',
      );
    }

    final trimmedNote = trimOptional(note);
    switch (kind) {
      case EntryKind.cash:
        if (amount <= 0) {
          throw const ValidationException(
            'Cash entry amount must be greater than zero.',
          );
        }
        return (
          amount: amount,
          giftNote: trimOptional(giftNote),
          note: trimmedNote,
        );
      case EntryKind.gift:
        if (amount < 0) {
          throw const ValidationException('Amount cannot be negative.');
        }
        final requiredGiftNote = trimRequired(giftNote ?? '', 'giftNote');
        return (
          amount: 0,
          giftNote: requiredGiftNote,
          note: trimmedNote,
        );
    }
  }
}
