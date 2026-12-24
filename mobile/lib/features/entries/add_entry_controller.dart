import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/people_repository.dart';
import '../../data/repositories/providers.dart';

/// Family key identifying Add Entry (when [entryId] is `null`) or Edit Entry
/// (when [entryId] is non-null).
typedef AddEntryArgs = ({String eventId, String? entryId});

/// Immutable form state for [AddEntryController].
@immutable
class AddEntryState {
  const AddEntryState({
    this.initialized = false,
    this.searchQuery = '',
    this.selectedPerson,
    this.inlineNewPersonOpen = false,
    this.newPersonName = '',
    this.newPersonVillage = '',
    this.newPersonPhone = '',
    this.newPersonRelation,
    this.kind = EntryKind.cash,
    this.amountDigits = '0',
    this.giftNote = '',
    this.note = '',
    this.selectedRelation,
    this.isCreatingPerson = false,
    this.isSaving = false,
  });

  final bool initialized;
  final String searchQuery;
  final Person? selectedPerson;
  final bool inlineNewPersonOpen;
  final String newPersonName;
  final String newPersonVillage;
  final String newPersonPhone;
  final String? newPersonRelation;
  final EntryKind kind;
  final String amountDigits;
  final String giftNote;
  final String note;
  final String? selectedRelation;
  final bool isCreatingPerson;
  final bool isSaving;

  int get amount => int.tryParse(amountDigits) ?? 0;

  bool get isValid {
    if (selectedPerson == null || isSaving) return false;
    return switch (kind) {
      EntryKind.cash => amount > 0,
      EntryKind.gift => giftNote.trim().isNotEmpty,
    };
  }

  AddEntryState copyWith({
    bool? initialized,
    String? searchQuery,
    Person? selectedPerson,
    bool clearSelectedPerson = false,
    bool? inlineNewPersonOpen,
    String? newPersonName,
    String? newPersonVillage,
    String? newPersonPhone,
    String? newPersonRelation,
    bool clearNewPersonRelation = false,
    EntryKind? kind,
    String? amountDigits,
    String? giftNote,
    String? note,
    String? selectedRelation,
    bool clearSelectedRelation = false,
    bool? isCreatingPerson,
    bool? isSaving,
  }) {
    return AddEntryState(
      initialized: initialized ?? this.initialized,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedPerson:
          clearSelectedPerson ? null : (selectedPerson ?? this.selectedPerson),
      inlineNewPersonOpen: inlineNewPersonOpen ?? this.inlineNewPersonOpen,
      newPersonName: newPersonName ?? this.newPersonName,
      newPersonVillage: newPersonVillage ?? this.newPersonVillage,
      newPersonPhone: newPersonPhone ?? this.newPersonPhone,
      newPersonRelation: clearNewPersonRelation
          ? null
          : (newPersonRelation ?? this.newPersonRelation),
      kind: kind ?? this.kind,
      amountDigits: amountDigits ?? this.amountDigits,
      giftNote: giftNote ?? this.giftNote,
      note: note ?? this.note,
      selectedRelation: clearSelectedRelation
          ? null
          : (selectedRelation ?? this.selectedRelation),
      isCreatingPerson: isCreatingPerson ?? this.isCreatingPerson,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Manages Add / Edit Entry form state keyed by `(eventId, entryId)`.
///
/// Widgets select only the fields they render so typing in the person search
/// box never rebuilds the number pad.
final addEntryControllerProvider = NotifierProvider.autoDispose
    .family<AddEntryController, AddEntryState, AddEntryArgs>(
  AddEntryController.new,
);

/// Watches up to 20 matching active people paired with their latest cash
/// exchange in a single SQL query.
final personSearchResultsProvider = StreamProvider.autoDispose
    .family<List<PersonWithLastExchange>, String>((ref, query) {
  return ref
      .watch(peopleRepositoryProvider)
      .watchPeopleWithLastExchange(query: query, limit: 20);
});

/// Watches the directional history hint for `(personId, eventDirection)`.
final entryHistoryHintProvider = StreamProvider.autoDispose.family<ExchangeHint?,
    ({String personId, EventDirection eventDirection})>((ref, args) {
  final repo = ref.watch(entriesRepositoryProvider);
  return switch (args.eventDirection) {
    EventDirection.attended => repo.watchReturnSuggestionDetail(args.personId),
    EventDirection.hosted => repo.watchLastGivenCashHint(args.personId),
  };
});

/// Riverpod 3.5 [Notifier] holding form state and persistence actions for Add
/// and Edit Entry modes.
class AddEntryController extends Notifier<AddEntryState> {
  AddEntryController(this.args);

  final AddEntryArgs args;

  static const int maxAmountDigits = 8;

  @override
  AddEntryState build() => AddEntryState(initialized: args.entryId == null);

  /// Populates form state once when editing an existing entry.
  void prefillFromExisting(EntryWithPerson existing) {
    if (state.initialized) return;
    final entry = existing.entry;
    final person = existing.person;
    state = AddEntryState(
      initialized: true,
      selectedPerson: person,
      selectedRelation: person.relation,
      kind: entry.kind,
      amountDigits: entry.kind == EntryKind.cash && entry.amount > 0
          ? entry.amount.toString()
          : '0',
      giftNote: entry.giftNote ?? '',
      note: entry.note ?? '',
    );
  }

  void setSearchQuery(String query) {
    if (query == state.searchQuery) return;
    state = state.copyWith(searchQuery: query);
  }

  void openInlineNewPerson(String prefilledName) {
    state = state.copyWith(
      inlineNewPersonOpen: true,
      newPersonName: prefilledName,
      newPersonVillage: '',
      newPersonPhone: '',
      clearNewPersonRelation: true,
    );
  }

  void closeInlineNewPerson() {
    state = state.copyWith(
      inlineNewPersonOpen: false,
      newPersonName: '',
      newPersonVillage: '',
      newPersonPhone: '',
      clearNewPersonRelation: true,
    );
  }

  void setNewPersonName(String value) {
    state = state.copyWith(newPersonName: value);
  }

  void setNewPersonVillage(String value) {
    state = state.copyWith(newPersonVillage: value);
  }

  void setNewPersonPhone(String value) {
    state = state.copyWith(newPersonPhone: value);
  }

  void toggleNewPersonRelation(String relationKey) {
    if (state.newPersonRelation == relationKey) {
      state = state.copyWith(clearNewPersonRelation: true);
    } else {
      state = state.copyWith(newPersonRelation: relationKey);
    }
  }

  void selectPerson(Person person) {
    state = state.copyWith(
      selectedPerson: person,
      inlineNewPersonOpen: false,
      newPersonName: '',
      newPersonVillage: '',
      newPersonPhone: '',
      clearNewPersonRelation: true,
      selectedRelation: person.relation,
      clearSelectedRelation: person.relation == null,
    );
  }

  void clearSelectedPerson() {
    state = state.copyWith(
      clearSelectedPerson: true,
      searchQuery: '',
      clearSelectedRelation: true,
    );
  }

  void setKind(EntryKind kind) {
    if (kind == state.kind) return;
    state = state.copyWith(kind: kind);
  }

  void appendDigit(String digits) {
    var current = state.amountDigits;
    if (current == '0') {
      current = '';
    }
    final remaining = maxAmountDigits - current.length;
    if (remaining <= 0) return;

    final toAppend =
        digits.length > remaining ? digits.substring(0, remaining) : digits;
    final next = '$current$toAppend';
    final normalized = next.replaceFirst(RegExp(r'^0+'), '');
    state = state.copyWith(
      amountDigits: normalized.isEmpty ? '0' : normalized,
    );
  }

  void backspaceDigit() {
    final current = state.amountDigits;
    if (current.length <= 1) {
      if (current != '0') {
        state = state.copyWith(amountDigits: '0');
      }
      return;
    }
    state = state.copyWith(
      amountDigits: current.substring(0, current.length - 1),
    );
  }

  void clearAmount() {
    if (state.amountDigits != '0') {
      state = state.copyWith(amountDigits: '0');
    }
  }

  void setQuickAmount(int amount) {
    if (amount <= 0) return;
    final text = amount.toString();
    final capped = text.length > maxAmountDigits
        ? text.substring(0, maxAmountDigits)
        : text;
    state = state.copyWith(amountDigits: capped);
  }

  void setGiftNote(String value) {
    if (value == state.giftNote) return;
    state = state.copyWith(giftNote: value);
  }

  void setNote(String value) {
    if (value == state.note) return;
    state = state.copyWith(note: value);
  }

  void toggleRelation(String relationKey) {
    if (state.selectedRelation == relationKey) {
      state = state.copyWith(clearSelectedRelation: true);
    } else {
      state = state.copyWith(selectedRelation: relationKey);
    }
  }

  /// Creates a new person via [PeopleRepository.create], selecting them if
  /// created or returning [DuplicatePeopleFound] when matches exist.
  Future<CreatePersonResult> submitNewPerson({
    bool allowDuplicate = false,
  }) async {
    state = state.copyWith(isCreatingPerson: true);
    try {
      final result = await ref.read(peopleRepositoryProvider).create(
            name: state.newPersonName,
            village: state.newPersonVillage,
            phone: state.newPersonPhone,
            relation: state.newPersonRelation,
            allowDuplicate: allowDuplicate,
          );
      if (!ref.mounted) return result;
      if (result case PersonCreated(:final person)) {
        selectPerson(person);
      }
      return result;
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isCreatingPerson: false);
      }
    }
  }

  /// Creates or updates the entry and updates the person's relation only if it
  /// changed.
  Future<Entry> saveEntry({required Event event}) async {
    final person = state.selectedPerson;
    if (person == null) {
      throw StateError('No person selected');
    }

    state = state.copyWith(isSaving: true);
    try {
      final nextRelation = state.selectedRelation;
      if (nextRelation != person.relation) {
        await ref.read(peopleRepositoryProvider).update(
              id: person.id,
              name: person.name,
              village: person.village,
              phone: person.phone,
              relation: nextRelation,
            );
      }

      final direction = switch (event.direction) {
        EventDirection.hosted => EntryDirection.received,
        EventDirection.attended => EntryDirection.given,
      };
      final kind = state.kind;
      final repo = ref.read(entriesRepositoryProvider);

      if (args.entryId != null) {
        return await repo.update(
          id: args.entryId!,
          eventId: event.id,
          personId: person.id,
          direction: direction,
          kind: kind,
          amount: kind == EntryKind.cash ? state.amount : 0,
          giftNote: kind == EntryKind.gift ? state.giftNote : null,
          note: state.note,
        );
      }

      return await repo.create(
        eventId: event.id,
        personId: person.id,
        direction: direction,
        kind: kind,
        amount: kind == EntryKind.cash ? state.amount : 0,
        giftNote: kind == EntryKind.gift ? state.giftNote : null,
        note: state.note,
      );
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false);
      }
    }
  }

  /// Soft-deletes the entry currently being edited.
  Future<void> deleteEntry() async {
    final id = args.entryId;
    if (id == null) return;
    state = state.copyWith(isSaving: true);
    try {
      await ref.read(entriesRepositoryProvider).softDelete(id);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false);
      }
    }
  }

  /// Clears person, amount, gift, note, and relation for "Save & next".
  void resetForNextEntry() {
    state = state.copyWith(
      clearSelectedPerson: true,
      searchQuery: '',
      inlineNewPersonOpen: false,
      newPersonName: '',
      newPersonVillage: '',
      newPersonPhone: '',
      clearNewPersonRelation: true,
      amountDigits: '0',
      giftNote: '',
      note: '',
      clearSelectedRelation: true,
    );
  }
}
