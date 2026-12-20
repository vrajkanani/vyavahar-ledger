import 'package:drift/drift.dart';

import 'sync_columns.dart';

/// People (guests, relatives, friends) involved in vyavahar entries.
@DataClassName('Person')
@TableIndex(name: 'idx_people_active_name', columns: {#deletedAt, #name})
class People extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1)();

  TextColumn get village => text().nullable()();

  TextColumn get phone => text().nullable()();

  TextColumn get relation => text().nullable()();
}
