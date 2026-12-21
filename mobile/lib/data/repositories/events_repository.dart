import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_columns.dart';
import 'repository_exceptions.dart';
import 'repository_helpers.dart';

/// An [Event] paired with its active cash total and active entry count.
class EventWithSummary {
  const EventWithSummary({
    required this.event,
    required this.totalCash,
    required this.entryCount,
  });

  final Event event;
  final int totalCash;
  final int entryCount;
}

/// Repository for creating, updating, soft-deleting, and querying [Event] rows.
class EventsRepository {
  EventsRepository(this._db);

  final AppDatabase _db;

  /// Creates an event, normalizing [date] to local midnight and validating
  /// [type] against [EventTypes.all].
  Future<Event> create({
    required String title,
    required String type,
    required EventDirection direction,
    required DateTime date,
    String? place,
  }) async {
    final trimmedTitle = trimRequired(title, 'title');
    final validatedType = _validateEventType(type);
    final normalizedDate = normalizeCalendarDay(date);
    final trimmedPlace = trimOptional(place);

    final id = generateRowId();
    final now = utcNow();
    await _db.into(_db.events).insert(
          EventsCompanion.insert(
            id: Value(id),
            title: trimmedTitle,
            type: validatedType,
            direction: direction,
            date: normalizedDate,
            place: Value(trimmedPlace),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    return _getActiveById(id);
  }

  /// Updates an active event, normalizing [date] to local midnight and bumping
  /// `updatedAt` (UTC).
  ///
  /// Rejects changing [direction] if active entries already reference this event.
  Future<Event> update({
    required String id,
    required String title,
    required String type,
    required EventDirection direction,
    required DateTime date,
    String? place,
  }) async {
    final trimmedTitle = trimRequired(title, 'title');
    final validatedType = _validateEventType(type);
    final normalizedDate = normalizeCalendarDay(date);
    final trimmedPlace = trimOptional(place);

    return _db.transaction(() async {
      final existing = await _getActiveById(id);
      if (existing.direction != direction) {
        final activeCount = await countActiveEntries(
          _db,
          _db.entries.eventId.equals(id),
        );
        if (activeCount > 0) {
          throw const ValidationException(
            'Cannot change event direction while active entries exist.',
          );
        }
      }

      final now = utcNow();
      await (_db.update(_db.events)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(
        EventsCompanion(
          title: Value(trimmedTitle),
          type: Value(validatedType),
          direction: Value(direction),
          date: Value(normalizedDate),
          place: Value(trimmedPlace),
          updatedAt: Value(now),
        ),
      );

      return _getActiveById(id);
    });
  }

  /// Soft-deletes an event if it has no active entries.
  ///
  /// Throws [ActiveEntriesExistException] when active entries exist, or
  /// [EntityNotFoundException] when the event is missing/already deleted.
  Future<void> softDelete(String id) async {
    await _db.transaction(() async {
      await _getActiveById(id);

      final activeCount = await countActiveEntries(
        _db,
        _db.entries.eventId.equals(id),
      );
      if (activeCount > 0) {
        throw ActiveEntriesExistException(
          'Cannot delete event while active entries exist.',
          activeEntryCount: activeCount,
        );
      }

      final now = utcNow();
      await (_db.update(_db.events)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(
        EventsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Watches active events on or after [fromDate] (defaults to today at local
  /// midnight), ordered by date ascending.
  Stream<List<Event>> watchUpcomingEvents({DateTime? fromDate}) {
    final startDay = normalizeCalendarDay(fromDate ?? DateTime.now());
    final query = _db.select(_db.events)
      ..where(
        (t) =>
            t.deletedAt.isNull() & t.date.isBiggerOrEqualValue(startDay),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.date),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch();
  }

  /// Watches all active events ordered by date descending.
  Stream<List<Event>> watchAllEvents() {
    final query = _db.select(_db.events)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch();
  }

  /// Watches a single active event by [id], or `null` if missing/deleted.
  Stream<Event?> watchEventById(String id) {
    final query = _db.select(_db.events)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull();
  }

  /// Watches active upcoming events (`date >= fromDate`) with their cash total
  /// and entry count computed in a single grouped SQL query.
  Stream<List<EventWithSummary>> watchUpcomingEventsWithSummary({
    DateTime? fromDate,
  }) {
    final startDay = normalizeCalendarDay(fromDate ?? DateTime.now());
    return _watchEventsWithSummary(
      filter: _db.events.date.isBiggerOrEqualValue(startDay),
      orderBy: [
        OrderingTerm.asc(_db.events.date),
        OrderingTerm.asc(_db.events.createdAt),
      ],
    );
  }

  /// Watches active past events (`date < beforeDate`) with their cash total
  /// and entry count computed in a single grouped SQL query.
  Stream<List<EventWithSummary>> watchPastEventsWithSummary({
    DateTime? beforeDate,
  }) {
    final startDay = normalizeCalendarDay(beforeDate ?? DateTime.now());
    return _watchEventsWithSummary(
      filter: _db.events.date.isSmallerThanValue(startDay),
      orderBy: [
        OrderingTerm.desc(_db.events.date),
        OrderingTerm.desc(_db.events.createdAt),
      ],
    );
  }

  Stream<List<EventWithSummary>> _watchEventsWithSummary({
    required Expression<bool> filter,
    required List<OrderingTerm> orderBy,
  }) {
    final cashExpr = CaseWhenExpression<int>(
      cases: [
        CaseWhen(
          _db.entries.kind.equalsValue(EntryKind.cash),
          then: _db.entries.amount,
        ),
      ],
      orElse: const Constant(0),
    ).sum();
    final entryCountExpr = _db.entries.id.count();

    final query = _db.select(_db.events).join([
      leftOuterJoin(
        _db.entries,
        _db.entries.eventId.equalsExp(_db.events.id) &
            _db.entries.deletedAt.isNull(),
        useColumns: false,
      ),
    ])
      ..addColumns([cashExpr, entryCountExpr])
      ..where(_db.events.deletedAt.isNull() & filter)
      ..groupBy([_db.events.id])
      ..orderBy(orderBy);

    return query.watch().map(
          (rows) => rows
              .map(
                (row) => EventWithSummary(
                  event: row.readTable(_db.events),
                  totalCash: row.read(cashExpr) ?? 0,
                  entryCount: row.read(entryCountExpr) ?? 0,
                ),
              )
              .toList(),
        );
  }

  String _validateEventType(String type) {
    final trimmed = trimRequired(type, 'type');
    if (!EventTypes.all.contains(trimmed)) {
      throw const ValidationException('Invalid event type.');
    }
    return trimmed;
  }

  Future<Event> _getActiveById(String id) async {
    final event = await (_db.select(_db.events)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (event == null) {
      throw const EntityNotFoundException('Event not found.');
    }
    return event;
  }
}
