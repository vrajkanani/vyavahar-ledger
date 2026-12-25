import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_columns.dart';
import 'repository_exceptions.dart';
import 'repository_helpers.dart';

/// Result returned when attempting to create a person.
sealed class CreatePersonResult {
  const CreatePersonResult();
}

/// Returned when a new [Person] row was created.
final class PersonCreated extends CreatePersonResult {
  const PersonCreated(this.person);

  final Person person;
}

/// Returned when one or more active matching people already exist.
final class DuplicatePeopleFound extends CreatePersonResult {
  const DuplicatePeopleFound(this.matches);

  final List<Person> matches;
}

/// Most recent active cash exchange metadata paired with a [Person].
class PersonLastExchange {
  const PersonLastExchange({
    required this.amount,
    required this.direction,
    required this.eventTitle,
    required this.eventDate,
  });

  final int amount;
  final EntryDirection direction;
  final String eventTitle;
  final DateTime eventDate;
}

/// A [Person] paired with their most recent cash entry (fetched in one query).
class PersonWithLastExchange {
  const PersonWithLastExchange({
    required this.person,
    this.lastExchange,
  });

  final Person person;
  final PersonLastExchange? lastExchange;
}

/// Repository for creating, updating, soft-deleting, and querying [Person] rows.
class PeopleRepository {
  PeopleRepository(this._db);

  final AppDatabase _db;

  /// Creates a person after checking for active duplicates by phone or
  /// case-insensitive name + village.
  ///
  /// Returns [DuplicatePeopleFound] if matches exist and [allowDuplicate] is
  /// `false`; otherwise inserts and returns [PersonCreated].
  Future<CreatePersonResult> create({
    required String name,
    String? village,
    String? phone,
    String? relation,
    bool allowDuplicate = false,
  }) async {
    final trimmedName = trimRequired(name, 'name');
    final trimmedVillage = trimOptional(village);
    final trimmedPhone = trimOptional(phone);
    final trimmedRelation = trimOptional(relation);

    return _db.transaction(() async {
      if (!allowDuplicate) {
        final matches = await _findDuplicates(
          name: trimmedName,
          village: trimmedVillage,
          phone: trimmedPhone,
        );
        if (matches.isNotEmpty) {
          return DuplicatePeopleFound(matches);
        }
      }

      final id = generateRowId();
      final now = utcNow();
      await _db.into(_db.people).insert(
            PeopleCompanion.insert(
              id: Value(id),
              name: trimmedName,
              village: Value(trimmedVillage),
              phone: Value(trimmedPhone),
              relation: Value(trimmedRelation),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      final created = await _getActiveById(id);
      return PersonCreated(created);
    });
  }

  /// Updates an active person's fields and bumps `updatedAt` (UTC).
  Future<Person> update({
    required String id,
    required String name,
    String? village,
    String? phone,
    String? relation,
  }) async {
    final trimmedName = trimRequired(name, 'name');
    final trimmedVillage = trimOptional(village);
    final trimmedPhone = trimOptional(phone);
    final trimmedRelation = trimOptional(relation);

    return _db.transaction(() async {
      await _getActiveById(id);
      final now = utcNow();

      await (_db.update(_db.people)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(
        PeopleCompanion(
          name: Value(trimmedName),
          village: Value(trimmedVillage),
          phone: Value(trimmedPhone),
          relation: Value(trimmedRelation),
          updatedAt: Value(now),
        ),
      );

      return _getActiveById(id);
    });
  }

  /// Soft-deletes a person if they have no active entries.
  ///
  /// Throws [ActiveEntriesExistException] when active entries exist, or
  /// [EntityNotFoundException] when the person is missing/already deleted.
  Future<void> softDelete(String id) async {
    await _db.transaction(() async {
      await _getActiveById(id);

      final activeCount = await countActiveEntries(
        _db,
        _db.entries.personId.equals(id),
      );
      if (activeCount > 0) {
        throw ActiveEntriesExistException(
          'Cannot delete person while active entries exist.',
          activeEntryCount: activeCount,
        );
      }

      final now = utcNow();
      await (_db.update(_db.people)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(
        PeopleCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Watches active people sorted alphabetically by name, optionally filtered
  /// by [query] across name, village, and phone digits (case-insensitive,
  /// LIKE-wildcard-escaped, UTF-8/Gujarati safe).
  Stream<List<Person>> watchActivePeople({String query = ''}) {
    final trimmed = query.trim();
    final select = _db.select(_db.people);
    if (trimmed.isEmpty) {
      select.where((t) => t.deletedAt.isNull());
    } else {
      final textPattern = '%${escapeLikePattern(trimmed)}%';
      final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
      final hasExtraDigits = digitsOnly.isNotEmpty && digitsOnly != trimmed;

      select.where((t) {
        Expression<bool> match = t.name.like(textPattern, escapeChar: r'\') |
            t.village.like(textPattern, escapeChar: r'\') |
            t.phone.like(textPattern, escapeChar: r'\');
        if (hasExtraDigits) {
          match = match |
              t.phone.like(
                '%${escapeLikePattern(digitsOnly)}%',
                escapeChar: r'\',
              );
        }
        return t.deletedAt.isNull() & match;
      });
    }
    select.orderBy([
      (t) => OrderingTerm.asc(t.name.lower()),
      (t) => OrderingTerm.asc(t.name),
    ]);
    return select.watch();
  }

  /// Watches a single active [Person] by [id], or `null` if missing/deleted.
  Stream<Person?> watchPersonById(String id) {
    final query = _db.select(_db.people)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull();
  }

  /// Watches active people whose name matches [query] (case-insensitive,
  /// LIKE-wildcard-escaped, UTF-8/Gujarati safe).
  Stream<List<Person>> searchByName(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return watchActivePeople();
    }

    final escaped = escapeLikePattern(trimmed);
    final select = _db.select(_db.people)
      ..where(
        (t) =>
            t.deletedAt.isNull() & t.name.like('%$escaped%', escapeChar: r'\'),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.name.lower()),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return select.watch();
  }

  /// Watches up to [limit] active people matching [query] (case-insensitive,
  /// LIKE-wildcard-escaped, UTF-8/Gujarati safe) paired with each person's most
  /// recent active cash entry in a single SQL query.
  Stream<List<PersonWithLastExchange>> watchPeopleWithLastExchange({
    String query = '',
    int limit = 20,
  }) {
    final trimmed = query.trim();
    final hasQuery = trimmed.isNotEmpty;
    final variables = <Variable<Object>>[
      if (hasQuery) Variable.withString('%${escapeLikePattern(trimmed)}%'),
      Variable.withInt(limit),
    ];

    final whereClause = hasQuery
        ? r"WHERE p.deleted_at IS NULL AND p.name LIKE ? ESCAPE '\'"
        : 'WHERE p.deleted_at IS NULL';

    final sql = '''
WITH latest_cash AS (
  SELECT
    en.person_id AS person_id,
    en.amount AS last_amount,
    en.direction AS last_direction,
    ev.title AS last_event_title,
    ev.date AS last_event_date,
    ROW_NUMBER() OVER (
      PARTITION BY en.person_id
      ORDER BY ev.date DESC, en.created_at DESC, en.id DESC
    ) AS rn
  FROM entries en
  INNER JOIN events ev ON ev.id = en.event_id
  WHERE en.deleted_at IS NULL
    AND ev.deleted_at IS NULL
    AND en.kind = 'cash'
    AND en.amount > 0
)
SELECT
  p.id,
  p.name,
  p.village,
  p.phone,
  p.relation,
  p.created_at,
  p.updated_at,
  p.deleted_at,
  lc.last_amount,
  lc.last_direction,
  lc.last_event_title,
  lc.last_event_date
FROM people p
LEFT JOIN latest_cash lc ON lc.person_id = p.id AND lc.rn = 1
$whereClause
ORDER BY LOWER(p.name) ASC, p.name ASC
LIMIT ?
''';

    return _db
        .customSelect(
          sql,
          variables: variables,
          readsFrom: {_db.people, _db.entries, _db.events},
        )
        .watch()
        .asyncMap(
          (rows) => Future.wait(
            rows.map((row) async {
              final person = await _db.people.mapFromRow(row);
              final lastAmount = row.readNullable<int>('last_amount');
              final lastDirectionRaw =
                  row.readNullable<String>('last_direction');
              final lastTitle = row.readNullable<String>('last_event_title');
              final lastDate = row.readNullable<DateTime>('last_event_date');

              PersonLastExchange? lastExchange;
              if (lastAmount != null &&
                  lastDirectionRaw != null &&
                  lastTitle != null &&
                  lastDate != null) {
                lastExchange = PersonLastExchange(
                  amount: lastAmount,
                  direction: EntryDirection.values.byName(lastDirectionRaw),
                  eventTitle: lastTitle,
                  eventDate: lastDate,
                );
              }

              return PersonWithLastExchange(
                person: person,
                lastExchange: lastExchange,
              );
            }),
          ),
        );
  }

  Future<Person> _getActiveById(String id) async {
    final person = await (_db.select(_db.people)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (person == null) {
      throw const EntityNotFoundException('Person not found.');
    }
    return person;
  }

  Future<List<Person>> _findDuplicates({
    required String name,
    required String? village,
    required String? phone,
  }) {
    final nameVillageCondition = village == null
        ? _db.people.name.lower().equals(name.toLowerCase()) &
            _db.people.village.isNull()
        : _db.people.name.lower().equals(name.toLowerCase()) &
            _db.people.village.lower().equals(village.toLowerCase());

    final duplicatePredicate = phone == null
        ? nameVillageCondition
        : _db.people.phone.equals(phone) | nameVillageCondition;

    final query = _db.select(_db.people)
      ..where((t) => t.deletedAt.isNull() & duplicatePredicate)
      ..orderBy([
        (t) => OrderingTerm.asc(t.name.lower()),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.get();
  }
}
