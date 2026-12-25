import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/formatters.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_background.dart';
import '../../core/ui/app_confirm_dialog.dart';
import '../../core/ui/app_dropdown_field.dart';
import '../../core/ui/app_loading_indicator.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/app_top_banner.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/glass_bottom_action_bar.dart';
import '../../core/ui/grouped_inset_card.dart';
import '../../core/ui/status_pill.dart';
import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/repository_exceptions.dart';
import '../entries/add_entry_screen.dart';
import 'events_providers.dart';

/// Detail view for a single function showing header, summary, search & sort,
/// and lazy tappable entries list.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery =
        ref.read(eventDetailFilterProvider(widget.eventId)).searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final l10n = context.l10n;

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.eventDeleteConfirmTitle,
      message: l10n.eventDeleteConfirmMessage,
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(eventsRepositoryProvider).softDelete(widget.eventId);
      if (context.mounted) {
        context.pop();
      }
    } on ActiveEntriesExistException {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.eventDeleteBlockedHasEntries,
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

  void _handleEntryFormResult(BuildContext context, AddEntryResult? result) {
    if (result == null || !context.mounted) return;
    final l10n = context.l10n;
    if (result.deletedEntryId case final deletedId?) {
      final entriesRepo = ref.read(entriesRepositoryProvider);
      showAppTopBanner(
        context,
        message: l10n.entryDeletedBanner,
        tone: AppBannerTone.info,
        duration: const Duration(seconds: 5),
        actionLabel: l10n.commonUndo,
        onAction: () {
          entriesRepo.restore(deletedId);
        },
      );
    } else if (result.saved) {
      showAppTopBanner(
        context,
        message: l10n.addEntrySavedShort,
        tone: AppBannerTone.positive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));
    final summaryAsync = ref.watch(eventSummaryProvider(widget.eventId));
    final entriesAsync = ref.watch(eventEntriesProvider(widget.eventId));
    final filter = ref.watch(eventDetailFilterProvider(widget.eventId));
    final filterNotifier =
        ref.read(eventDetailFilterProvider(widget.eventId).notifier);

    if (_searchController.text != filter.searchQuery) {
      _searchController.value = TextEditingValue(
        text: filter.searchQuery,
        selection: TextSelection.collapsed(offset: filter.searchQuery.length),
      );
    }

    final Widget body = eventAsync.when(
      loading: () => const AppLoadingScreen(key: ValueKey('detail_loading')),
      error: (error, stackTrace) => AppBackground(
        key: const ValueKey('detail_error'),
        child: AppPageScaffold(
          title: l10n.navFunctions,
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
      data: (event) {
        if (event == null) {
          return AppBackground(
            key: const ValueKey('detail_not_found'),
            child: AppPageScaffold(
              title: l10n.navFunctions,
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
          );
        }

        final summary = summaryAsync.value ??
            const EventSummary(totalCash: 0, entryCount: 0, giftCount: 0);
        final entries = entriesAsync.value ?? const <EventEntryWithPerson>[];
        final hasActiveSearch = filter.searchQuery.trim().isNotEmpty;
        final hasAnyEntries = summary.entryCount > 0 || hasActiveSearch;

        final filteredCash = entries.fold<int>(
          0,
          (sum, item) =>
              sum + (item.entry.kind == EntryKind.cash ? item.entry.amount : 0),
        );

        return AppBackground(
          key: const ValueKey('detail_content'),
          child: AppPageScaffold(
            title: event.title,
            onRefresh: () async {
              ref.invalidate(eventByIdProvider(widget.eventId));
              ref.invalidate(eventSummaryProvider(widget.eventId));
              ref.invalidate(eventEntriesProvider(widget.eventId));
              try {
                await Future.wait([
                  ref.read(eventByIdProvider(widget.eventId).future),
                  ref.read(eventSummaryProvider(widget.eventId).future),
                  ref.read(eventEntriesProvider(widget.eventId).future),
                ]);
              } catch (_) {
                // Stream errors are already rendered cleanly in the screen.
              }
            },
            leading: AppCircleIconButton(
              tooltip: l10n.commonBackTooltip,
              icon: Icons.chevron_left,
              iconSize: 28,
              onPressed: () => context.pop(),
            ),
            actions: [
              AppCircleIconButton(
                tooltip: l10n.eventDetailEditTooltip,
                icon: Icons.edit_outlined,
                iconSize: 22,
                onPressed: () => context.push(AppRoutes.eventEdit(event.id)),
              ),
              AppCircleIconButton(
                tooltip: l10n.eventDetailDeleteTooltip,
                icon: Icons.delete_outline,
                iconSize: 22,
                color: Theme.of(context).colorScheme.error,
                onPressed: () => _confirmAndDelete(context),
              ),
            ],
            bottomBar: GlassBottomActionBar(
              child: FilledButton.icon(
                onPressed: () async {
                  final result = await context.push<AddEntryResult>(
                    AppRoutes.entryCreate(event.id),
                  );
                  if (context.mounted) {
                    _handleEntryFormResult(context, result);
                  }
                },
                icon: const Icon(Icons.add, size: 24),
                label: Text(l10n.eventDetailAddEntryButton),
              ),
            ),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                ),
                sliver: SliverList.list(
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppTokens.space12),
                      child: _EventHeaderCard(event: event),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppTokens.space16),
                      child: _EventSummaryCard(
                        summary: summary,
                        isHosted: event.direction == EventDirection.hosted,
                      ),
                    ),
                    SectionHeader(title: l10n.eventDetailEntriesHeading),
                    if (hasAnyEntries) ...[
                      _EntriesSearchAndSortBar(
                        searchController: _searchController,
                        searchQuery: filter.searchQuery,
                        sortOrder: filter.sortOrder,
                        onSearchChanged: filterNotifier.setSearchQuery,
                        onClearSearch: () {
                          _searchController.clear();
                          filterNotifier.resetSearch();
                        },
                        onSortChanged: filterNotifier.setSortOrder,
                      ),
                      const SizedBox(height: AppTokens.space12),
                    ],
                    if (hasActiveSearch)
                      Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppTokens.space12),
                        child: Text(
                          l10n.entryFilteredSummary(
                            entries.length,
                            summary.entryCount,
                            formatRupees(l10n.localeName, filteredCash),
                          ),
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              if (entriesAsync.isLoading && !entriesAsync.hasValue)
                const SliverPadding(
                  padding: EdgeInsets.all(AppTokens.space24),
                  sliver: SliverToBoxAdapter(
                    child: Center(child: AppLoadingIndicator()),
                  ),
                )
              else if (entries.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: hasActiveSearch
                        ? Card(
                            child: EmptyState(
                              icon: Icons.search_off_outlined,
                              title: l10n.entrySearchEmptyMessage,
                              description: filter.searchQuery.trim(),
                              actionLabel: l10n.entrySearchResetButton,
                              onAction: () {
                                _searchController.clear();
                                filterNotifier.resetSearch();
                              },
                            ),
                          )
                        : Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppTokens.space24),
                              child: Text(
                                l10n.eventDetailNoEntries,
                                style: Theme.of(context).textTheme.bodyLarge,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16,
                  ),
                  sliver: SliverList.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final item = entries[index];
                      return _LazyEntryCardTile(
                        item: item,
                        isFirst: index == 0,
                        isLast: index == entries.length - 1,
                        onTap: () async {
                          final result = await context.push<AddEntryResult>(
                            AppRoutes.entryEdit(event.id, item.entry.id),
                          );
                          if (context.mounted) {
                            _handleEntryFormResult(context, result);
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: body,
    );
  }
}

class _EntriesSearchAndSortBar extends StatelessWidget {
  const _EntriesSearchAndSortBar({
    required this.searchController,
    required this.searchQuery,
    required this.sortOrder,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onSortChanged,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final EntrySortOrder sortOrder;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<EntrySortOrder> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: l10n.entrySearchHint,
            prefixIcon: Icon(Icons.search, color: colors.secondary),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: l10n.entrySearchResetButton,
                    onPressed: onClearSearch,
                    icon: Icon(Icons.close, color: colors.onSurfaceVariant),
                  )
                : null,
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        AppDropdownField<EntrySortOrder>(
          value: sortOrder,
          onChanged: onSortChanged,
          options: [
            AppDropdownOption(
              value: EntrySortOrder.latestFirst,
              label: l10n.entrySortLatest,
              icon: Icons.schedule_outlined,
            ),
            AppDropdownOption(
              value: EntrySortOrder.nameAsc,
              label: l10n.entrySortNameAZ,
              icon: Icons.sort_by_alpha,
            ),
            AppDropdownOption(
              value: EntrySortOrder.amountDesc,
              label: l10n.entrySortAmountHigh,
              icon: Icons.currency_rupee,
            ),
          ],
        ),
      ],
    );
  }
}

class _EventHeaderCard extends StatelessWidget {
  const _EventHeaderCard({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final isHosted = event.direction == EventDirection.hosted;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    eventTypeIcon(event.type),
                    size: 24,
                    color: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Wrap(
                    spacing: AppTokens.space8,
                    runSpacing: AppTokens.space8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        localizedEventTypeLabel(l10n, event.type),
                        style: theme.textTheme.titleMedium,
                      ),
                      StatusPill(
                        label: isHosted
                            ? l10n.functionDirectionHostedShort
                            : l10n.functionDirectionAttendedShort,
                        tone: isHosted
                            ? StatusPillTone.positive
                            : StatusPillTone.warning,
                        icon: isHosted
                            ? Icons.home_outlined
                            : Icons.directions_walk,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 20,
                  color: colors.secondary,
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: Text(
                    formatEventDate(l10n.localeName, event.date),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            if (event.place != null) ...[
              const SizedBox(height: AppTokens.space8),
              Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 20,
                    color: colors.secondary,
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      event.place!,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventSummaryCard extends StatelessWidget {
  const _EventSummaryCard({
    required this.summary,
    required this.isHosted,
  });

  final EventSummary summary;
  final bool isHosted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    isHosted
                        ? l10n.functionTotalCashReceived
                        : l10n.functionTotalCash,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Text(
                  formatRupees(l10n.localeName, summary.totalCash),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: isHosted
                        ? semantic.onPositiveContainer
                        : colors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            const Divider(),
            const SizedBox(height: AppTokens.space12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.functionEntryCount(summary.entryCount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Text(
                    l10n.functionGiftCount(summary.giftCount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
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

class _LazyEntryCardTile extends StatelessWidget {
  const _LazyEntryCardTile({
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final EventEntryWithPerson item;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(AppTokens.radiusCard) : Radius.zero,
      bottom:
          isLast ? const Radius.circular(AppTokens.radiusCard) : Radius.zero,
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
          child: _EntryListRow(item: item),
        ),
      ),
    );
  }
}

class _EntryListRow extends StatelessWidget {
  const _EntryListRow({required this.item});

  final EventEntryWithPerson item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final entry = item.entry;
    final isCash = entry.kind == EntryKind.cash;
    final isReceived = entry.direction == EntryDirection.received;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.personName,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (item.personVillage != null) ...[
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      item.personVillage!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  if (!isCash && entry.giftNote != null) ...[
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      entry.giftNote!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  if (entry.note != null) ...[
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      entry.note!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (isCash)
                  Text(
                    formatRupees(l10n.localeName, entry.amount),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                else
                  Icon(
                    Icons.card_giftcard_outlined,
                    size: 24,
                    color: colors.primary,
                  ),
                const SizedBox(height: AppTokens.space4),
                StatusPill(
                  label: isReceived
                      ? l10n.entryDirectionReceivedBadge
                      : l10n.entryDirectionGivenBadge,
                  tone: isReceived
                      ? StatusPillTone.positive
                      : StatusPillTone.warning,
                  icon: isReceived ? Icons.south_west : Icons.north_east,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
