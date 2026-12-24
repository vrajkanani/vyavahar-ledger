import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/ui/app_top_banner.dart';
import '../../../core/ui/tactile_press.dart';
import '../../../data/app_database.dart';
import '../../../data/repositories/people_repository.dart';
import '../../../data/repositories/repository_exceptions.dart';
import '../add_entry_controller.dart';

/// Person search, inline new-person creation, and duplicate confirmation sheet.
class PersonSelectorSection extends ConsumerStatefulWidget {
  const PersonSelectorSection({
    super.key,
    required this.entryArgs,
    required this.searchFocusNode,
  });

  final AddEntryArgs entryArgs;
  final FocusNode searchFocusNode;

  @override
  ConsumerState<PersonSelectorSection> createState() =>
      _PersonSelectorSectionState();
}

class _PersonSelectorSectionState extends ConsumerState<PersonSelectorSection> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newNameController = TextEditingController();
  final TextEditingController _newVillageController = TextEditingController();
  final TextEditingController _newPhoneController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _newNameController.dispose();
    _newVillageController.dispose();
    _newPhoneController.dispose();
    super.dispose();
  }

  Future<void> _submitNewPerson(BuildContext context) async {
    final l10n = context.l10n;
    final notifier =
        ref.read(addEntryControllerProvider(widget.entryArgs).notifier);

    if (_newNameController.text.trim().isEmpty) {
      showAppTopBanner(
        context,
        message: l10n.addEntryPersonNameRequiredError,
        tone: AppBannerTone.warning,
      );
      return;
    }

    try {
      final result = await notifier.submitNewPerson();
      if (!context.mounted) return;
      if (result case DuplicatePeopleFound(:final matches)) {
        await _showDuplicateSheet(context, matches);
      } else if (result is PersonCreated) {
        _searchController.clear();
      }
    } on ValidationException {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.addEntryPersonNameRequiredError,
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

  Future<void> _showDuplicateSheet(
    BuildContext context,
    List<Person> matches,
  ) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final notifier =
        ref.read(addEntryControllerProvider(widget.entryArgs).notifier);

    final picked = await showModalBottomSheet<({bool addNew, Person? person})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space16,
              AppTokens.space24,
              AppTokens.space16,
              AppTokens.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.addEntryDuplicateTitle,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  l10n.addEntryDuplicateSubtitle,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppTokens.space16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: matches.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppTokens.space8),
                    itemBuilder: (itemContext, index) {
                      final match = matches[index];
                      final details = [
                        if (match.village != null) match.village!,
                        if (match.phone != null) match.phone!,
                      ].join(' · ');

                      return Container(
                        padding: const EdgeInsets.all(AppTokens.space12),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHigh,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusCard),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              match.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (details.isNotEmpty) ...[
                              const SizedBox(height: AppTokens.space4),
                              Text(
                                details,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                            const SizedBox(height: AppTokens.space12),
                            OutlinedButton(
                              onPressed: () => Navigator.of(sheetContext).pop(
                                (addNew: false, person: match),
                              ),
                              child: Text(l10n.addEntryDuplicateSamePersonButton),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(
                    (addNew: true, person: null),
                  ),
                  child: Text(l10n.addEntryDuplicateAddNewButton),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked == null || !context.mounted) return;
    if (picked.person != null) {
      notifier.selectPerson(picked.person!);
      _searchController.clear();
    } else if (picked.addNew) {
      final created = await notifier.submitNewPerson(allowDuplicate: true);
      if (created is PersonCreated && context.mounted) {
        _searchController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = addEntryControllerProvider(widget.entryArgs);

    final selectedPerson = ref.watch(provider.select((s) => s.selectedPerson));
    final searchQuery = ref.watch(provider.select((s) => s.searchQuery));
    final inlineOpen =
        ref.watch(provider.select((s) => s.inlineNewPersonOpen));
    final isCreatingPerson =
        ref.watch(provider.select((s) => s.isCreatingPerson));
    final newPersonRelation =
        ref.watch(provider.select((s) => s.newPersonRelation));
    final notifier = ref.read(provider.notifier);

    // Keep text controllers aligned when state resets on "Save & next".
    if (_searchController.text != searchQuery) {
      _searchController.value = TextEditingValue(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    if (selectedPerson != null) {
      return _SelectedPersonCard(
        person: selectedPerson,
        onChange: () {
          notifier.clearSelectedPerson();
          _searchController.clear();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) widget.searchFocusNode.requestFocus();
          });
        },
      );
    }

    final resultsAsync = ref.watch(personSearchResultsProvider(searchQuery));
    final trimmedQuery = searchQuery.trim();
    final results = resultsAsync.value ?? const <PersonWithLastExchange>[];
    final hasExactMatch = trimmedQuery.isNotEmpty &&
        results.any(
          (r) => r.person.name.toLowerCase() == trimmedQuery.toLowerCase(),
        );
    final showAddNewRow = trimmedQuery.isNotEmpty && !hasExactMatch && !inlineOpen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          focusNode: widget.searchFocusNode,
          textInputAction: TextInputAction.search,
          onChanged: notifier.setSearchQuery,
          decoration: InputDecoration(
            hintText: l10n.addEntrySearchHint,
            prefixIcon: Icon(Icons.search, color: colors.secondary),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: l10n.commonDismissTooltip,
                    onPressed: () {
                      _searchController.clear();
                      notifier.setSearchQuery('');
                    },
                    icon: Icon(Icons.close, color: colors.onSurfaceVariant),
                  )
                : null,
          ),
        ),
        if (inlineOpen) ...[
          const SizedBox(height: AppTokens.space12),
          _InlineNewPersonPanel(
            nameController: _newNameController,
            villageController: _newVillageController,
            phoneController: _newPhoneController,
            selectedRelation: newPersonRelation,
            isSubmitting: isCreatingPerson,
            onNameChanged: notifier.setNewPersonName,
            onVillageChanged: notifier.setNewPersonVillage,
            onPhoneChanged: notifier.setNewPersonPhone,
            onRelationTap: notifier.toggleNewPersonRelation,
            onCancel: notifier.closeInlineNewPerson,
            onSubmit: () => _submitNewPerson(context),
          ),
        ] else if (results.isNotEmpty || showAddNewRow) ...[
          const SizedBox(height: AppTokens.space8),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              border: Border.all(color: colors.outline),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: results.length + (showAddNewRow ? 1 : 0),
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                if (showAddNewRow && index == results.length) {
                  return InkWell(
                    onTap: () {
                      _newNameController.text = trimmedQuery;
                      _newVillageController.clear();
                      _newPhoneController.clear();
                      notifier.openInlineNewPerson(trimmedQuery);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space16,
                          vertical: AppTokens.space12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_add_alt_1_outlined,
                              color: colors.secondary,
                              size: 22,
                            ),
                            const SizedBox(width: AppTokens.space12),
                            Expanded(
                              child: Text(
                                l10n.addEntryAddNewPersonRow(trimmedQuery),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final item = results[index];
                return _PersonSuggestionTile(
                  item: item,
                  onTap: () => notifier.selectPerson(item.person),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectedPersonCard extends StatelessWidget {
  const _SelectedPersonCard({
    required this.person,
    required this.onChange,
  });

  final Person person;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final details = [
      if (person.village != null) person.village!,
      if (person.phone != null) person.phone!,
    ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      details,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            TextButton(
              onPressed: onChange,
              style: TextButton.styleFrom(
                minimumSize: const Size(64, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space12,
                ),
              ),
              child: Text(l10n.addEntryChangePersonButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonSuggestionTile extends StatelessWidget {
  const _PersonSuggestionTile({
    required this.item,
    required this.onTap,
  });

  final PersonWithLastExchange item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final person = item.person;
    final last = item.lastExchange;

    final subtitleParts = <String>[
      if (person.village != null) person.village!,
      if (last != null)
        l10n.addEntryLastExchangeLine(
          formatRupees(l10n.localeName, last.amount),
          last.eventTitle,
          last.eventDate.year.toString(),
        ),
    ];

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: AppTokens.space12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.name,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (subtitleParts.isNotEmpty) ...[
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        subtitleParts.join(' · '),
                        style: theme.textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              Icon(
                Icons.chevron_right,
                size: 22,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineNewPersonPanel extends StatelessWidget {
  const _InlineNewPersonPanel({
    required this.nameController,
    required this.villageController,
    required this.phoneController,
    required this.selectedRelation,
    required this.isSubmitting,
    required this.onNameChanged,
    required this.onVillageChanged,
    required this.onPhoneChanged,
    required this.onRelationTap,
    required this.onCancel,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final TextEditingController villageController;
  final TextEditingController phoneController;
  final String? selectedRelation;
  final bool isSubmitting;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onVillageChanged;
  final ValueChanged<String> onPhoneChanged;
  final ValueChanged<String> onRelationTap;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addEntryNewPersonHeading,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppTokens.space12),
            TextField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              onChanged: onNameChanged,
              decoration: InputDecoration(
                labelText: l10n.addEntryPersonNameLabel,
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            TextField(
              controller: villageController,
              textInputAction: TextInputAction.next,
              onChanged: onVillageChanged,
              decoration: InputDecoration(
                labelText: l10n.addEntryPersonVillageLabel,
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: onPhoneChanged,
              decoration: InputDecoration(
                labelText: l10n.addEntryPersonPhoneLabel,
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            Text(
              l10n.addEntryRelationLabel,
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: AppTokens.space8),
            RelationChipGroup(
              selectedRelation: selectedRelation,
              onTapRelation: onRelationTap,
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isSubmitting ? null : onCancel,
                    child: Text(l10n.commonCancel),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: FilledButton(
                    onPressed: isSubmitting ? null : onSubmit,
                    child: Text(l10n.addEntryAddPersonButton),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared selectable relation chips (`mama`, `kaka`, `friend`, `neighbour`,
/// `other`), reused on both the inline new-person panel and main form.
class RelationChipGroup extends StatelessWidget {
  const RelationChipGroup({
    super.key,
    required this.selectedRelation,
    required this.onTapRelation,
  });

  final String? selectedRelation;
  final ValueChanged<String> onTapRelation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Wrap(
      spacing: AppTokens.space8,
      runSpacing: AppTokens.space8,
      children: [
        for (final key in PersonRelations.all)
          _RelationPillChip(
            label: localizedPersonRelationLabel(l10n, key),
            selected: selectedRelation == key,
            colors: colors,
            isDark: isDark,
            theme: theme,
            onTap: () => onTapRelation(key),
          ),
      ],
    );
  }
}

class _RelationPillChip extends StatefulWidget {
  const _RelationPillChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.isDark,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final ColorScheme colors;
  final bool isDark;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  State<_RelationPillChip> createState() => _RelationPillChipState();
}

class _RelationPillChipState extends State<_RelationPillChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final pillRadius = BorderRadius.circular(AppTokens.radiusPill);
    final bg = widget.selected
        ? widget.colors.primary
        : widget.colors.surfaceContainer;
    final border = widget.selected
        ? widget.colors.primary
        : widget.colors.outline;
    final fg = widget.selected
        ? widget.colors.onPrimary
        : widget.colors.onSurface;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: TactilePressEffect(
        pressed: _pressed,
        borderRadius: pillRadius,
        child: Material(
          color: bg,
          shape: StadiumBorder(
            side: BorderSide(color: border, width: widget.selected ? 1.5 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                  vertical: AppTokens.space8,
                ),
                child: Center(
                  widthFactor: 1.0,
                  child: Text(
                    widget.label,
                    style: widget.theme.textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight:
                          widget.selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
