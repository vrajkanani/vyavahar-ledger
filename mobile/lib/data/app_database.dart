import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/entries_table.dart';
import 'tables/events_table.dart';
import 'tables/people_table.dart';
import 'tables/sync_columns.dart' show generateRowId;

export 'tables/entries_table.dart' show EntryDirection, EntryKind;
export 'tables/events_table.dart' show EventDirection, EventTypes;
export 'tables/people_table.dart' show PersonRelations;

part 'app_database.g.dart';

/// Local-first Drift SQLite database for Vevahar Book.
@DriftDatabase(tables: [People, Events, Entries])
class AppDatabase extends _$AppDatabase {
  /// Creates the database using [executor], or the default Drift Flutter
  /// connection when omitted.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON;');
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'vevahar_book');
  }
}
