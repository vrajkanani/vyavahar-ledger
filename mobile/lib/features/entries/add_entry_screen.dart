import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/formatters.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_background.dart';
import '../../core/ui/app_confirm_dialog.dart';
import '../../core/ui/app_loading_indicator.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/app_top_banner.dart';
import '../../core/ui/glass_bottom_action_bar.dart';
import '../../core/ui/status_pill.dart';
import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/repository_exceptions.dart';
import '../events/events_providers.dart';
import '../people/people_providers.dart';
import 'add_entry_controller.dart';
import 'widgets/amount_keypad_section.dart';
import 'widgets/history_hint_banner.dart';
import 'widgets/person_selector_section.dart';

/// Result returned when closing [AddEntryScreen] after saving or deleting.
class AddEntryResult {
  const AddEntryResult({
    this.saved = false,
    this.deletedEntryId,
  });

  final bool saved;
  final String? deletedEntryId;
}

/// Fast single-handed screen for recording or editing a cash/gift vyavahar
/// entry. Pass [entryId] to open in edit mode, or [initialPersonId] to
/// preselect a person when creating an entry from Person History.
class AddEntryScreen extends ConsumerStatefulWidget {
  const AddEntryScreen({
    super.key,
    required this.eventId,
    this.entryId,
    this.initialPersonId,
  });

  final String eventId;
  final String? entryId;
  final String? initialPersonId;

  @override
  ConsumerState<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends ConsumerState<AddEntryScreen> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _noteController = TextEditingController();

  bool get _isEditing => widget.entryId != null;

  AddEntryArgs get _entryArgs => (
        eventId: widget.eventId,
        entryId: widget.entryId,
      );

  @override
  void dispose() {
    _scrollController.dispose();
    _searchFocusNode.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave({
    required BuildContext context,
    required Event event,
    required bool saveAndNext,
  }) async {
    final l10n = context.l10n;
    final provider = addEntryControllerProvider(_entryArgs);
    final notifier = ref.read(provider.notifier);
    final currentState = ref.read(provider);
    final selectedPerson = currentState.selectedPerson;
    if (!currentState.isValid || selectedPerson == null) {
      showAppTopBanner(
        context,
        message: l10n.addEntryValidationError,
        tone: AppBannerTone.warning,
      );
      return;
    }

    final savedKind = currentState.kind;
    final savedAmount = currentState.amount;
    final savedGiftNote = currentState.giftNote.trim();
    final savedPersonName = selectedPerson.name;

    try {
      final savedEntry = await notifier.saveEntry(event: event);
      HapticFeedback.mediumImpact();
      if (!context.mounted) return;

      if (_isEditing || !saveAndNext) {
        context.pop(const AddEntryResult(saved: true));
        return;
      }

      notifier.resetForNextEntry();
      _noteController.clear();
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
      if (!context.mounted) return;
      _searchFocusNode.requestFocus();

      final summaryValue = savedKind == EntryKind.cash
          ? formatRupees(l10n.localeName, savedAmount)
          : savedGiftNote;
      final entriesRepo = ref.read(entriesRepositoryProvider);
      showAppTopBanner(
        context,
        message: l10n.addEntrySavedWithSummary(savedPersonName, summaryValue),
        tone: AppBannerTone.positive,
        duration: const Duration(seconds: 5),
        actionLabel: l10n.commonUndo,
        onAction: () {
          entriesRepo.softDelete(savedEntry.id);
        },
      );
    } on ValidationException {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.addEntryValidationError,
          tone: AppBannerTone.warning,
        );
      }
    } on RepositoryException {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.commonGenericError,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    EntryWithPerson existing,
  ) async {
    final l10n = context.l10n;
    final currentState = ref.read(addEntryControllerProvider(_entryArgs));
    final personName =
        currentState.selectedPerson?.name ?? existing.person.name;
    final entry = existing.entry;
    final valueSummary = entry.kind == EntryKind.cash
        ? formatRupees(l10n.localeName, entry.amount)
        : (entry.giftNote ?? '');

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.editEntryDeleteConfirmTitle,
      message: l10n.editEntryDeleteConfirmMessage(personName, valueSummary),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(addEntryControllerProvider(_entryArgs).notifier).deleteEntry();
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        context.pop(AddEntryResult(deletedEntryId: widget.entryId));
      }
    } on RepositoryException {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.commonGenericError,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));
    final existingAsync = _isEditing
        ? ref.watch(entryWithPersonProvider(widget.entryId!))
        : const AsyncData<EntryWithPerson?>(null);
    final initialPersonAsync =
        (!_isEditing && widget.initialPersonId != null)
            ? ref.watch(personByIdProvider(widget.initialPersonId!))
            : const AsyncData<Person?>(null);

    final screenTitle = _isEditing ? l10n.editEntryTitle : l10n.addEntryTitle;

    Widget wrapTransition(Widget child) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: child,
      );
    }

    if (eventAsync.isLoading ||
        (_isEditing && existingAsync.isLoading) ||
        (!_isEditing &&
            widget.initialPersonId != null &&
            initialPersonAsync.isLoading)) {
      return wrapTransition(
        const AppLoadingScreen(key: ValueKey('entry_loading')),
      );
    }

    if (eventAsync.hasError || (_isEditing && existingAsync.hasError)) {
      return wrapTransition(
        AppBackground(
          key: const ValueKey('entry_error'),
          child: AppPageScaffold(
            title: screenTitle,
            leading: AppCircleIconButton(
              tooltip: l10n.commonBackTooltip,
              icon: Icons.chevron_left,
              iconSize: 28,
              onPressed: () => context.pop(),
            ),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(l10n.commonGenericError)),
              ),
            ],
          ),
        ),
      );
    }

    final event = eventAsync.value;
    final existing = existingAsync.value;
    if (event == null || (_isEditing && existing == null)) {
      return wrapTransition(
        AppBackground(
          key: const ValueKey('entry_not_found'),
          child: AppPageScaffold(
            title: screenTitle,
            leading: AppCircleIconButton(
              tooltip: l10n.commonBackTooltip,
              icon: Icons.chevron_left,
              iconSize: 28,
              onPressed: () => context.pop(),
            ),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTokens.space24),
                    child: Text(
                      l10n.eventDetailNotFound,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_isEditing && existing != null) {
      final initialized = ref.watch(
        addEntryControllerProvider(_entryArgs).select((s) => s.initialized),
      );
      if (!initialized) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref
                .read(addEntryControllerProvider(_entryArgs).notifier)
                .prefillFromExisting(existing);
          }
        });
        return wrapTransition(
          const AppLoadingScreen(key: ValueKey('entry_loading')),
        );
      }
    }

    return wrapTransition(
      AppBackground(
        key: const ValueKey('entry_content'),
        child: AppPageScaffold(
          scrollController: _scrollController,
          title: screenTitle,
          leading: AppCircleIconButton(
            tooltip: l10n.commonBackTooltip,
            icon: Icons.chevron_left,
            iconSize: 28,
            onPressed: () => context.pop(),
          ),
          bottomBar: _AddEntryBottomBar(
            entryArgs: _entryArgs,
            isEditing: _isEditing,
            onSave: () => _handleSave(
              context: context,
              event: event,
              saveAndNext: false,
            ),
            onSaveAndNext: () => _handleSave(
              context: context,
              event: event,
              saveAndNext: true,
            ),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
              ),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _EventDirectionHeaderCard(event: event),
                        const SizedBox(height: AppTokens.space16),
                        PersonSelectorSection(
                          entryArgs: _entryArgs,
                          searchFocusNode: _searchFocusNode,
                          initialPerson: initialPersonAsync.value,
                        ),
                        const SizedBox(height: AppTokens.space16),
                        HistoryHintBanner(
                          entryArgs: _entryArgs,
                          eventDirection: event.direction,
                        ),
                        _ConditionalHintSpacer(entryArgs: _entryArgs),
                        AmountKeypadSection(entryArgs: _entryArgs),
                        const SizedBox(height: AppTokens.space16),
                        _EntryRelationSection(entryArgs: _entryArgs),
                        const SizedBox(height: AppTokens.space16),
                        _EntryNoteSection(
                          entryArgs: _entryArgs,
                          controller: _noteController,
                        ),
                        if (_isEditing && existing != null) ...[
                          const SizedBox(height: AppTokens.space24),
                          _DeleteEntryButton(
                            entryArgs: _entryArgs,
                            label: l10n.editEntryDeleteButton,
                            onPressed: () =>
                                _confirmAndDelete(context, existing),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteEntryButton extends ConsumerWidget {
  const _DeleteEntryButton({
    required this.entryArgs,
    required this.label,
    required this.onPressed,
  });

  final AddEntryArgs entryArgs;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final isSaving = ref.watch(
      addEntryControllerProvider(entryArgs).select((s) => s.isSaving),
    );

    return OutlinedButton.icon(
      onPressed: isSaving ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        foregroundColor: colors.error,
        backgroundColor: colors.errorContainer.withValues(alpha: 0.35),
        side: BorderSide(color: colors.error, width: 1.5),
      ),
      icon: const Icon(Icons.delete_outline, size: 22),
      label: Text(label),
    );
  }
}

class _EventDirectionHeaderCard extends StatelessWidget {
  const _EventDirectionHeaderCard({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isHosted = event.direction == EventDirection.hosted;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusPill(
              label: isHosted
                  ? l10n.addEntryReceivedFrom
                  : l10n.addEntryGivenTo,
              tone: isHosted ? StatusPillTone.positive : StatusPillTone.warning,
              icon: isHosted ? Icons.south_west : Icons.north_east,
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              event.title,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              formatEventDate(l10n.localeName, event.date),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConditionalHintSpacer extends ConsumerWidget {
  const _ConditionalHintSpacer({required this.entryArgs});

  final AddEntryArgs entryArgs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventByIdProvider(entryArgs.eventId)).value;
    final person = ref.watch(
      addEntryControllerProvider(entryArgs).select((s) => s.selectedPerson),
    );
    if (event == null || person == null) {
      return const SizedBox.shrink();
    }
    final hint = ref
        .watch(
          entryHistoryHintProvider(
            (personId: person.id, eventDirection: event.direction),
          ),
        )
        .value;
    return hint == null
        ? const SizedBox.shrink()
        : const SizedBox(height: AppTokens.space16);
  }
}

class _EntryRelationSection extends ConsumerWidget {
  const _EntryRelationSection({required this.entryArgs});

  final AddEntryArgs entryArgs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final provider = addEntryControllerProvider(entryArgs);
    final selectedRelation =
        ref.watch(provider.select((s) => s.selectedRelation));
    final notifier = ref.read(provider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.addEntryRelationLabel,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppTokens.space8),
        RelationChipGroup(
          selectedRelation: selectedRelation,
          onTapRelation: notifier.toggleRelation,
        ),
      ],
    );
  }
}

class _EntryNoteSection extends ConsumerWidget {
  const _EntryNoteSection({
    required this.entryArgs,
    required this.controller,
  });

  final AddEntryArgs entryArgs;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = addEntryControllerProvider(entryArgs);
    final note = ref.watch(provider.select((s) => s.note));
    final notifier = ref.read(provider.notifier);

    if (controller.text != note) {
      controller.value = TextEditingValue(
        text: note,
        selection: TextSelection.collapsed(offset: note.length),
      );
    }

    return TextField(
      controller: controller,
      maxLines: 1,
      textInputAction: TextInputAction.done,
      onChanged: notifier.setNote,
      decoration: InputDecoration(
        labelText: l10n.addEntryNoteLabel,
        hintText: l10n.addEntryNoteHint,
      ),
    );
  }
}

class _AddEntryBottomBar extends ConsumerWidget {
  const _AddEntryBottomBar({
    required this.entryArgs,
    required this.isEditing,
    required this.onSave,
    required this.onSaveAndNext,
  });

  final AddEntryArgs entryArgs;
  final bool isEditing;
  final VoidCallback onSave;
  final VoidCallback onSaveAndNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isValid = ref.watch(
      addEntryControllerProvider(entryArgs).select((s) => s.isValid),
    );

    if (isEditing) {
      return GlassBottomActionBar(
        child: FilledButton(
          onPressed: isValid ? onSave : null,
          child: Text(l10n.editEntrySaveChangesButton),
        ),
      );
    }

    return GlassBottomActionBar(
      secondaryChild: OutlinedButton(
        onPressed: isValid ? onSave : null,
        child: Text(l10n.eventFormSaveButton),
      ),
      child: FilledButton(
        onPressed: isValid ? onSaveAndNext : null,
        child: Text(l10n.addEntrySaveAndNextButton),
      ),
    );
  }
}
