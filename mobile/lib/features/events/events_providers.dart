import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/events_repository.dart';
import '../../data/repositories/providers.dart';

/// Streams upcoming active events (`date >= today`) with grouped summaries.
final upcomingEventsWithSummaryProvider =
    StreamProvider.autoDispose<List<EventWithSummary>>((ref) {
  return ref.watch(eventsRepositoryProvider).watchUpcomingEventsWithSummary();
});

/// Streams past active events (`date < today`) with grouped summaries.
final pastEventsWithSummaryProvider =
    StreamProvider.autoDispose<List<EventWithSummary>>((ref) {
  return ref.watch(eventsRepositoryProvider).watchPastEventsWithSummary();
});

/// Streams a single active [Event] by id.
final eventByIdProvider =
    StreamProvider.autoDispose.family<Event?, String>((ref, eventId) {
  return ref.watch(eventsRepositoryProvider).watchEventById(eventId);
});

/// Streams aggregated cash, entry count, and gift count for an event.
final eventSummaryProvider =
    StreamProvider.autoDispose.family<EventSummary, String>((ref, eventId) {
  return ref.watch(entriesRepositoryProvider).watchEventSummary(eventId);
});

/// Streams active entries for an event paired with person names.
final eventEntriesProvider = StreamProvider.autoDispose
    .family<List<EventEntryWithPerson>, String>((ref, eventId) {
  return ref.watch(entriesRepositoryProvider).watchEntriesForEvent(eventId);
});
