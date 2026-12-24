import 'package:flutter/foundation.dart';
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

/// Streams a single active [Entry] + [Person] by entry id for edit mode.
final entryWithPersonProvider =
    StreamProvider.autoDispose.family<EntryWithPerson?, String>((ref, entryId) {
  return ref.watch(entriesRepositoryProvider).watchEntryWithPerson(entryId);
});

/// Persisted search & sort filter for a function detail screen.
@immutable
class EventDetailFilterState {
  const EventDetailFilterState({
    this.searchQuery = '',
    this.sortOrder = EntrySortOrder.latestFirst,
  });

  final String searchQuery;
  final EntrySortOrder sortOrder;

  EventDetailFilterState copyWith({
    String? searchQuery,
    EntrySortOrder? sortOrder,
  }) {
    return EventDetailFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// Holds search text and sort choice per `eventId`, surviving rotation and
/// navigation to/from the edit screen.
final eventDetailFilterProvider = NotifierProvider.family<
    EventDetailFilterController, EventDetailFilterState, String>(
  EventDetailFilterController.new,
);

class EventDetailFilterController extends Notifier<EventDetailFilterState> {
  EventDetailFilterController(this.eventId);

  final String eventId;

  @override
  EventDetailFilterState build() => const EventDetailFilterState();

  void setSearchQuery(String query) {
    if (query == state.searchQuery) return;
    state = state.copyWith(searchQuery: query);
  }

  void setSortOrder(EntrySortOrder order) {
    if (order == state.sortOrder) return;
    state = state.copyWith(sortOrder: order);
  }

  void resetSearch() {
    if (state.searchQuery.isEmpty) return;
    state = state.copyWith(searchQuery: '');
  }
}

/// Streams filtered and sorted entries for [eventId].
final eventEntriesProvider = StreamProvider.autoDispose
    .family<List<EventEntryWithPerson>, String>((ref, eventId) {
  final filter = ref.watch(eventDetailFilterProvider(eventId));
  return ref.watch(entriesRepositoryProvider).watchEntriesForEvent(
        eventId,
        searchQuery: filter.searchQuery,
        sortOrder: filter.sortOrder,
      );
});
