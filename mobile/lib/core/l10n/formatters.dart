import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/tables/events_table.dart';
import '../../data/tables/people_table.dart';
import 'l10n.dart';

/// Formats integer rupee amounts using Indian grouping (`₹1,25,000`).
String formatRupees(String localeName, int amount) {
  final effectiveLocale = localeName == 'en' ? 'en_IN' : localeName;
  return NumberFormat.currency(
    locale: effectiveLocale,
    symbol: '₹',
    decimalDigits: 0,
  ).format(amount);
}

/// Formats a calendar date in the active locale (e.g. Gujarati, Hindi, English).
String formatEventDate(String localeName, DateTime date) {
  return DateFormat.yMMMd(localeName).format(date);
}

/// Returns the localized display label for an [EventTypes] key.
String localizedEventTypeLabel(AppLocalizations l10n, String typeKey) {
  return switch (typeKey) {
    EventTypes.wedding => l10n.eventTypeWedding,
    EventTypes.engagement => l10n.eventTypeEngagement,
    EventTypes.housewarming => l10n.eventTypeHousewarming,
    EventTypes.babyShower => l10n.eventTypeBabyShower,
    EventTypes.memorial => l10n.eventTypeMemorial,
    _ => l10n.eventTypeOther,
  };
}

/// Returns a distinct Material icon for an [EventTypes] key.
IconData eventTypeIcon(String typeKey) {
  return switch (typeKey) {
    EventTypes.wedding => Icons.favorite_outline,
    EventTypes.engagement => Icons.diamond_outlined,
    EventTypes.housewarming => Icons.home_outlined,
    EventTypes.babyShower => Icons.child_friendly_outlined,
    EventTypes.memorial => Icons.local_florist_outlined,
    _ => Icons.celebration_outlined,
  };
}

/// Returns the localized display label for a [PersonRelations] key.
String localizedPersonRelationLabel(AppLocalizations l10n, String relationKey) {
  return switch (relationKey) {
    PersonRelations.mama => l10n.relationMama,
    PersonRelations.kaka => l10n.relationKaka,
    PersonRelations.friend => l10n.relationFriend,
    PersonRelations.neighbour => l10n.relationNeighbour,
    _ => l10n.relationOther,
  };
}
