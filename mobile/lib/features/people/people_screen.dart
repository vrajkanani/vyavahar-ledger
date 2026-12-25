import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_loading_indicator.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/empty_state.dart';
import '../../data/app_database.dart';
import 'people_providers.dart';
import 'widgets/person_form_sheet.dart';

/// People directory tab with total count in the large title, search by name,
/// village, or phone digits, lazy alphabetical rows, empty states, and `+` FAB.
class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(peopleSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddPersonSheet(BuildContext context) async {
    final person = await showPersonFormSheet(context);
    if (person != null && context.mounted) {
      context.push(AppRoutes.personDetail(person.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final searchQuery = ref.watch(peopleSearchQueryProvider);
    final queryNotifier = ref.read(peopleSearchQueryProvider.notifier);
    final peopleAsync = ref.watch(peopleDirectoryProvider);
    final totalCountAsync = ref.watch(totalPeopleCountProvider);

    if (_searchController.text != searchQuery) {
      _searchController.value = TextEditingValue(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    final people = peopleAsync.value ?? const <Person>[];
    final totalCount = totalCountAsync.value;
    final hasAnyDirectoryRows =
        people.isNotEmpty || searchQuery.trim().isNotEmpty;

    return AppPageScaffold(
      title: l10n.navPeople,
      titleSubtitle:
          totalCount != null ? l10n.peopleCountLabel(totalCount) : null,
      scrollController: _scrollController,
      onRefresh: () async {
        ref.invalidate(totalPeopleCountProvider);
        ref.invalidate(peopleDirectoryProvider);
        try {
          await Future.wait([
            ref.read(totalPeopleCountProvider.future),
            ref.read(peopleDirectoryProvider.future),
          ]);
        } catch (_) {
          // Stream errors are already rendered cleanly in the sliver state.
        }
      },
      floatingActionButton: hasAnyDirectoryRows
          ? FloatingActionButton(
              heroTag: 'people_fab',
              tooltip: l10n.addEntryAddPersonButton,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: const CircleBorder(),
              onPressed: () => _openAddPersonSheet(context),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      slivers: _buildSlivers(
        context: context,
        searchQuery: searchQuery,
        queryNotifier: queryNotifier,
        peopleAsync: peopleAsync,
      ),
    );
  }

  List<Widget> _buildSlivers({
    required BuildContext context,
    required String searchQuery,
    required PeopleSearchQueryController queryNotifier,
    required AsyncValue<List<Person>> peopleAsync,
  }) {
    final l10n = context.l10n;

    if (peopleAsync.isLoading && !peopleAsync.hasValue) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: AppLoadingIndicator()),
        ),
      ];
    }

    if (peopleAsync.hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: Text(
                l10n.commonGenericError,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ];
    }

    final rows = peopleAsync.value ?? const <Person>[];
    final hasQuery = searchQuery.trim().isNotEmpty;

    if (rows.isEmpty && !hasQuery) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppTokens.space32),
            child: EmptyState(
              icon: Icons.people_outline,
              title: l10n.peopleEmptyTitle,
              description: l10n.peopleEmptyMessage,
              actionLabel: l10n.addEntryAddPersonButton,
              onAction: () => _openAddPersonSheet(context),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        sliver: SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: queryNotifier.setQuery,
              decoration: InputDecoration(
                hintText: l10n.peopleSearchHint,
                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: l10n.entrySearchResetButton,
                        onPressed: () {
                          _searchController.clear();
                          queryNotifier.reset();
                        },
                        icon: Icon(
                          Icons.close,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      if (rows.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.only(top: AppTokens.space24),
          sliver: SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.person_search_outlined,
              title: l10n.peopleSearchEmptyTitle,
              description: l10n.peopleSearchEmptyMessage,
              actionLabel: l10n.entrySearchResetButton,
              actionIcon: Icons.refresh,
              onAction: () {
                _searchController.clear();
                queryNotifier.reset();
              },
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          sliver: SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final person = rows[index];
              return _LazyPersonCardTile(
                person: person,
                isFirst: index == 0,
                isLast: index == rows.length - 1,
                onTap: () => context.push(AppRoutes.personDetail(person.id)),
              );
            },
          ),
        ),
    ];
  }
}

class _LazyPersonCardTile extends StatelessWidget {
  const _LazyPersonCardTile({
    required this.person,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final Person person;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final stackVillageBelow = MediaQuery.textScalerOf(context).scale(1.0) >= 1.6;
    final hasPhone = person.phone != null && person.phone!.isNotEmpty;
    final hasVillage = person.village != null && person.village!.isNotEmpty;

    final borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(AppTokens.radiusCard) : Radius.zero,
      bottom:
          isLast ? const Radius.circular(AppTokens.radiusCard) : Radius.zero,
    );

    final nameStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );
    final secondaryStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: borderRadius,
        border: Border(
          left: BorderSide(color: colors.outline, width: 1),
          right: BorderSide(color: colors.outline, width: 1),
          top: isFirst
              ? BorderSide(color: colors.outline, width: 1)
              : BorderSide.none,
          bottom: BorderSide(color: colors.outline, width: 1),
        ),
        boxShadow: isLast ? AppTokens.cardShadows(isDark) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          person.name,
                          style: nameStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (hasPhone) ...[
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            person.phone!,
                            style: secondaryStyle?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (stackVillageBelow && hasVillage) ...[
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            person.village!,
                            style: secondaryStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!stackVillageBelow && hasVillage) ...[
                    const SizedBox(width: AppTokens.space12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 132),
                      child: Text(
                        person.village!,
                        style: secondaryStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                  const SizedBox(width: AppTokens.space8),
                  Icon(
                    Icons.chevron_right,
                    color: colors.onSurfaceVariant,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
