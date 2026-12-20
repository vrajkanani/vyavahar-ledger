import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_columns.dart';
import 'repository_exceptions.dart';
import 'repository_helpers.dart';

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
