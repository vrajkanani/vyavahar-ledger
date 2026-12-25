import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/ui/app_top_banner.dart';
import '../../../data/app_database.dart';
import '../../../data/repositories/people_repository.dart';
import '../../../data/repositories/repository_exceptions.dart';
import '../../people/widgets/contact_pick_helper.dart';
import '../../people/widgets/duplicate_person_sheet.dart';
import '../../people/widgets/new_person_form.dart';
import '../add_entry_controller.dart';

export '../../people/widgets/new_person_form.dart' show RelationChipGroup;

/// Person search, inline new-person creation, and duplicate confirmation sheet.
class PersonSelectorSection extends ConsumerStatefulWidget {
  const PersonSelectorSection({
    super.key,
    required this.entryArgs,
    required this.searchFocusNode,
    this.initialPerson,
  });

  final AddEntryArgs entryArgs;
  final FocusNode searchFocusNode;

  /// Optional person preselected when arriving from Person History.
  final Person? initialPerson;

  @override
  ConsumerState<PersonSelectorSection> createState() =>
      _PersonSelectorSectionState();
}

class _PersonSelectorSectionState extends ConsumerState<PersonSelectorSection> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newNameController = TextEditingController();
  final TextEditingController _newVillageController = TextEditingController();
  final TextEditingController _newPhoneController = TextEditingController();
  bool _appliedInitialPerson = false;
  bool _isPickingContact = false;

  @override
  void dispose() {
    _searchController.dispose();
    _newNameController.dispose();
    _newVillageController.dispose();
    _newPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickFromContacts() async {
    if (_isPickingContact) return;
    setState(() => _isPickingContact = true);
    final notifier =
        ref.read(addEntryControllerProvider(widget.entryArgs).notifier);
    try {
      await pickContactIntoPersonControllers(
        context: context,
        ref: ref,
        nameController: _newNameController,
        phoneController: _newPhoneController,
        onNameChanged: notifier.setNewPersonName,
        onPhoneChanged: notifier.setNewPersonPhone,
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingContact = false);
      }
    }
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
        final picked = await showDuplicatePersonSheet(
          context,
          matches: matches,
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = addEntryControllerProvider(widget.entryArgs);

    final initialPerson = widget.initialPerson;
    if (!_appliedInitialPerson && initialPerson != null) {
      _appliedInitialPerson = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (ref.read(provider).selectedPerson == null) {
          ref.read(provider.notifier).selectPerson(initialPerson);
        }
      });
    }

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
          NewPersonForm(
            nameController: _newNameController,
            villageController: _newVillageController,
            phoneController: _newPhoneController,
            selectedRelation: newPersonRelation,
            isSubmitting: isCreatingPerson,
            isPickingContact: _isPickingContact,
            onNameChanged: notifier.setNewPersonName,
            onVillageChanged: notifier.setNewPersonVillage,
            onPhoneChanged: notifier.setNewPersonPhone,
            onRelationTap: notifier.toggleNewPersonRelation,
            onPickFromContacts: _pickFromContacts,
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
