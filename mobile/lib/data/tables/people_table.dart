import 'package:drift/drift.dart';

import 'sync_columns.dart';

/// Stable lowercase relation keys stored in [People.relation].
///
/// Display labels are resolved in the UI via localization.
abstract final class PersonRelations {
  static const String mama = 'mama';
  static const String kaka = 'kaka';
  static const String friend = 'friend';
  static const String neighbour = 'neighbour';
  static const String other = 'other';

  static const List<String> all = [
    mama,
    kaka,
    friend,
    neighbour,
    other,
  ];
}

/// People (guests, relatives, friends) involved in vyavahar entries.
@DataClassName('Person')
@TableIndex(name: 'idx_people_active_name', columns: {#deletedAt, #name})
class People extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1)();

  TextColumn get village => text().nullable()();

  TextColumn get phone => text().nullable()();

  TextColumn get relation => text().nullable()();
}
