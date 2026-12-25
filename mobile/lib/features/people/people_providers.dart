import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/repository_helpers.dart';

/// Kept alive across tab switches so search text persists on the People tab.
final peopleSearchQueryProvider =
    NotifierProvider<PeopleSearchQueryController, String>(
  PeopleSearchQueryController.new,
);

class PeopleSearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    if (query == state) return;
    state = query;
  }

  void reset() {
    if (state.isEmpty) return;
    state = '';
  }
}

/// Watches total count of active people for the People tab large title.
final totalPeopleCountProvider = StreamProvider.autoDispose<int>((ref) {
  return ref
      .watch(peopleRepositoryProvider)
      .watchActivePeople()
      .map((people) => people.length);
});

/// Watches active people filtered by the People tab search box across name,
/// village, and phone digits, sorted alphabetically by name.
final peopleDirectoryProvider =
    StreamProvider.autoDispose<List<Person>>((ref) {
  final query = ref.watch(peopleSearchQueryProvider);
  return ref.watch(peopleRepositoryProvider).watchActivePeople(query: query);
});

/// Watches a single active [Person] by id.
final personByIdProvider =
    StreamProvider.autoDispose.family<Person?, String>((ref, personId) {
  return ref.watch(peopleRepositoryProvider).watchPersonById(personId);
});

/// Watches active total received and total given amounts for [personId].
final personLedgerProvider =
    StreamProvider.autoDispose.family<PersonLedger, String>((ref, personId) {
  return ref.watch(entriesRepositoryProvider).watchPersonLedger(personId);
});

/// Watches active timeline entries for [personId], newest first.
final personEntriesProvider = StreamProvider.autoDispose
    .family<List<PersonEntryWithEvent>, String>((ref, personId) {
  return ref.watch(entriesRepositoryProvider).watchEntriesForPerson(personId);
});

/// Watches all active events ordered upcoming-first (ascending), then recent
/// past (descending), for the function picker sheet on Person History.
final eventsForPersonPickerProvider =
    StreamProvider.autoDispose<List<Event>>((ref) {
  return ref.watch(eventsRepositoryProvider).watchAllEvents().map((events) {
    final today = normalizeCalendarDay(DateTime.now());
    final upcoming = <Event>[];
    final past = <Event>[];
    for (final event in events) {
      if (!event.date.isBefore(today)) {
        upcoming.add(event);
      } else {
        past.add(event);
      }
    }
    upcoming.sort((a, b) {
      final dateCmp = a.date.compareTo(b.date);
      if (dateCmp != 0) return dateCmp;
      return a.createdAt.compareTo(b.createdAt);
    });
    return [...upcoming, ...past];
  });
});
