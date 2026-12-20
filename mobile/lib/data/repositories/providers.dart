import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_database.dart';
import 'entries_repository.dart';
import 'events_repository.dart';
import 'people_repository.dart';

/// Provides the singleton local [AppDatabase] and closes it when disposed.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Provides [PeopleRepository] backed by [appDatabaseProvider].
final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  return PeopleRepository(ref.watch(appDatabaseProvider));
});

/// Provides [EventsRepository] backed by [appDatabaseProvider].
final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(ref.watch(appDatabaseProvider));
});

/// Provides [EntriesRepository] backed by [appDatabaseProvider].
final entriesRepositoryProvider = Provider<EntriesRepository>((ref) {
  return EntriesRepository(ref.watch(appDatabaseProvider));
});
