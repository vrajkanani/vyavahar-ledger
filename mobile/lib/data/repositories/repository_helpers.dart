import 'package:drift/drift.dart';

import '../app_database.dart';
import 'repository_exceptions.dart';

/// Returns current UTC timestamp for audit/sync columns.
DateTime utcNow() => DateTime.now().toUtc();

/// Trims [value] and throws [ValidationException] if empty.
String trimRequired(String value, String fieldName) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ValidationException('$fieldName cannot be empty.');
  }
  return trimmed;
}

/// Trims [value] and normalizes empty strings to `null`.
String? trimOptional(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Normalizes [date] to local calendar midnight (00:00:00.000).
DateTime normalizeCalendarDay(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Escapes SQLite `LIKE` wildcards (`\`, `%`, `_`) using `\` as escape char.
String escapeLikePattern(String query) {
  return query
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}

/// Counts active (non-deleted) entries matching [predicate].
Future<int> countActiveEntries(
  AppDatabase db,
  Expression<bool> predicate,
) async {
  final countExpr = db.entries.id.count();
  final query = db.selectOnly(db.entries)
    ..addColumns([countExpr])
    ..where(predicate & db.entries.deletedAt.isNull());
  final row = await query.getSingle();
  return row.read(countExpr) ?? 0;
}
