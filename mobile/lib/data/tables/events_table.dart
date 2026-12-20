import 'package:drift/drift.dart';

import 'sync_columns.dart';

/// Whether the user's family hosted the event or attended someone else's.
enum EventDirection { hosted, attended }

/// Stable lowercase keys stored in [Events.type].
///
/// Display labels are resolved later in the UI via localization.
abstract final class EventTypes {
  static const String wedding = 'wedding';
  static const String engagement = 'engagement';
  static const String housewarming = 'housewarming';
  static const String babyShower = 'baby_shower';
  static const String memorial = 'memorial';
  static const String other = 'other';

  static const List<String> all = [
    wedding,
    engagement,
    housewarming,
    babyShower,
    memorial,
    other,
  ];
}

/// Weddings and social functions where vyavahar occurs.
@DataClassName('Event')
@TableIndex(name: 'idx_events_active_date', columns: {#deletedAt, #date})
class Events extends Table with SyncColumns {
  TextColumn get title => text().withLength(min: 1)();

  TextColumn get type => text().withLength(min: 1)();

  TextColumn get direction => textEnum<EventDirection>()();

  DateTimeColumn get date => dateTime()();

  TextColumn get place => text().nullable()();
}
