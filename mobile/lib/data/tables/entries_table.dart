import 'package:drift/drift.dart';

import 'events_table.dart';
import 'people_table.dart';
import 'sync_columns.dart';

/// Whether shagun or chandlo was received from or given to a person.
enum EntryDirection { received, given }

/// Whether the entry represents cash in integer rupees or a physical gift.
enum EntryKind { cash, gift }

/// Individual shagun, chandlo, or gift record linking an [Event] and [Person].
@DataClassName('Entry')
@TableIndex(name: 'idx_entries_event_active', columns: {#eventId, #deletedAt})
@TableIndex(name: 'idx_entries_person_active', columns: {#personId, #deletedAt})
class Entries extends Table with SyncColumns {
  TextColumn get eventId =>
      text().references(Events, #id, onDelete: KeyAction.restrict)();

  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.restrict)();

  TextColumn get direction => textEnum<EntryDirection>()();

  TextColumn get kind => textEnum<EntryKind>()();

  IntColumn get amount => integer().withDefault(const Constant(0))();

  TextColumn get giftNote => text().nullable()();

  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => const ['CHECK (amount >= 0)'];
}
