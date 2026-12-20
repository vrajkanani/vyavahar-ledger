import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Generates a device-local UUID v4 identifier for new rows.
String generateRowId() => _uuid.v4();

/// Shared sync and audit columns required on every local-first table.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(() => generateRowId())();

  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
