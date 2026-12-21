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
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/app_top_banner.dart';
import '../../core/ui/glass_header.dart';
import '../../core/ui/grouped_inset_card.dart';
import '../../core/ui/status_pill.dart';
import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/repository_exceptions.dart';
import 'events_providers.dart';

/// Detail view for a single function showing header, summary, and read-only
/// entries list.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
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
      await ref.read(eventsRepositoryProvider).softDelete(eventId);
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final eventAsync = ref.watch(eventByIdProvider(eventId));
    final summaryAsync = ref.watch(eventSummaryProvider(eventId));
    final entriesAsync = ref.watch(eventEntriesProvider(eventId));

    return eventAsync.when(
      loading: () => const AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stackTrace) => AppBackground(
        child: AppPageScaffold(
          title: l10n.navFunctions,
          leading: AppCircleIconButton(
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
            child: AppPageScaffold(
              title: l10n.navFunctions,
              leading: AppCircleIconButton(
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

        return AppBackground(
          child: AppPageScaffold(
            title: event.title,
            leading: AppCircleIconButton(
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
                onPressed: () => _confirmAndDelete(context, ref),
              ),
            ],
            bottomBar: GlassBottomActionBar(
              child: FilledButton.icon(
                onPressed: () {
                  showAppTopBanner(
                    context,
                    message: l10n.eventDetailAddEntryComingSoon,
                    tone: AppBannerTone.info,
                  );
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
                sliver: SliverList.builder(
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    return switch (index) {
                      0 => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppTokens.space12),
                          child: _EventHeaderCard(event: event),
                        ),
                      1 => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppTokens.space16),
                          child: _EventSummaryCard(
                            summary: summary,
                            isHosted: event.direction == EventDirection.hosted,
                          ),
                        ),
                      2 => SectionHeader(title: l10n.eventDetailEntriesHeading),
                      _ => entries.isEmpty
                          ? Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppTokens.space24),
                                child: Text(
                                  l10n.eventDetailNoEntries,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : GroupedInsetCard(
                              children: [
                                for (final item in entries)
                                  _ReadOnlyEntryRow(item: item),
                              ],
                            ),
                    };
                  },
                ),
              ),
            ],
          ),
        );
      },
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

class _ReadOnlyEntryRow extends StatelessWidget {
  const _ReadOnlyEntryRow({required this.item});

  final EventEntryWithPerson item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final entry = item.entry;
    final isCash = entry.kind == EntryKind.cash;
    final isReceived = entry.direction == EntryDirection.received;

    return Padding(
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
                if (entry.note != null) ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    entry.note!,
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
                    ? l10n.functionDirectionHostedShort
                    : l10n.functionDirectionAttendedShort,
                tone: isReceived
                    ? StatusPillTone.positive
                    : StatusPillTone.warning,
                icon: isReceived ? Icons.south_west : Icons.north_east,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
