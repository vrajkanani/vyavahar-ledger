import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/formatters.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_background.dart';
import '../../core/ui/app_confirm_dialog.dart';
import '../../core/ui/app_loading_indicator.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/app_top_banner.dart';
import '../../core/ui/grouped_inset_card.dart';
import '../../core/ui/status_pill.dart';
import '../../data/app_database.dart';
import '../../data/repositories/entries_repository.dart';
import '../../data/repositories/providers.dart';
import '../../data/repositories/repository_exceptions.dart';
import 'people_providers.dart';
import 'widgets/person_form_sheet.dart';

/// Displays a person's profile, net balance card, call action, quick
/// "Add entry for this person" flow, edit/delete actions, and lazy timeline.
class PersonHistoryScreen extends ConsumerWidget {
  const PersonHistoryScreen({
    super.key,
    required this.personId,
  });

  final String personId;

  Future<void> _dialPhone(BuildContext context, String phone) async {
    final l10n = context.l10n;
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.personHistoryCallError,
          tone: AppBannerTone.error,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.personHistoryCallError,
          tone: AppBannerTone.error,
        );
      }
    }
  }

  Future<void> _editPerson(BuildContext context, Person person) async {
    final updated = await showPersonFormSheet(context, existing: person);
    if (updated != null && context.mounted) {
      showAppTopBanner(
        context,
        message: context.l10n.addEntrySavedShort,
        tone: AppBannerTone.positive,
      );
    }
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    Person person,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.personDeleteConfirmTitle,
      message: l10n.personDeleteConfirmMessage(person.name),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(peopleRepositoryProvider).softDelete(person.id);
      if (context.mounted) {
        context.pop();
      }
    } on ActiveEntriesExistException {
      if (context.mounted) {
        showAppTopBanner(
          context,
          message: l10n.personDeleteBlockedHasEntries,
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

  Future<void> _openFunctionPicker(
    BuildContext context,
    Person person,
  ) async {
    final colors = Theme.of(context).colorScheme;
    final chosenEvent = await showModalBottomSheet<Event>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (_) => const _FunctionPickerSheet(),
    );
    if (chosenEvent != null && context.mounted) {
      context.push(
        AppRoutes.entryCreate(chosenEvent.id, personId: person.id),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final personAsync = ref.watch(personByIdProvider(personId));
    final ledgerAsync = ref.watch(personLedgerProvider(personId));
    final entriesAsync = ref.watch(personEntriesProvider(personId));

    final Widget body = personAsync.when(
      loading: () => const AppLoadingScreen(key: ValueKey('person_loading')),
      error: (error, stackTrace) => AppBackground(
        key: const ValueKey('person_error'),
        child: AppPageScaffold(
          title: l10n.navPeople,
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
      data: (person) {
        if (person == null) {
          return AppBackground(
            key: const ValueKey('person_not_found'),
            child: AppPageScaffold(
              title: l10n.navPeople,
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
                        l10n.personHistoryNotFound,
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

        final ledger = ledgerAsync.value ??
            const PersonLedger(totalReceived: 0, totalGiven: 0);
        final entries = entriesAsync.value ?? const <PersonEntryWithEvent>[];

        return AppBackground(
          key: const ValueKey('person_content'),
          child: AppPageScaffold(
            title: person.name,
            onRefresh: () async {
              ref.invalidate(personByIdProvider(personId));
              ref.invalidate(personLedgerProvider(personId));
              ref.invalidate(personEntriesProvider(personId));
              try {
                await Future.wait([
                  ref.read(personByIdProvider(personId).future),
                  ref.read(personLedgerProvider(personId).future),
                  ref.read(personEntriesProvider(personId).future),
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
                onPressed: () => _editPerson(context, person),
              ),
              AppCircleIconButton(
                tooltip: l10n.eventDetailDeleteTooltip,
                icon: Icons.delete_outline,
                iconSize: 22,
                color: Theme.of(context).colorScheme.error,
                onPressed: () => _confirmAndDelete(context, ref, person),
              ),
            ],
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                ),
                sliver: SliverList.list(
                  children: [
                    _PersonProfileCard(
                      person: person,
                      onCall: person.phone != null && person.phone!.isNotEmpty
                          ? () => _dialPhone(context, person.phone!)
                          : null,
                    ),
                    const SizedBox(height: AppTokens.space12),
                    _PersonExchangeSummaryCard(ledger: ledger),
                    _LastExchangeLines(entries: entries),
                    const SizedBox(height: AppTokens.space16),
                    FilledButton.icon(
                      onPressed: () => _openFunctionPicker(context, person),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      icon: const Icon(Icons.add, size: 24),
                      label: Text(l10n.personHistoryAddEntryButton),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    SectionHeader(title: l10n.personHistoryTimelineHeading),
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
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.space24),
                        child: Text(
                          l10n.personHistoryNoEntries,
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
                      return _TimelineEntryTile(
                        item: item,
                        isFirst: index == 0,
                        isLast: index == entries.length - 1,
                        onTap: () => context.push(
                          AppRoutes.eventDetail(item.entry.eventId),
                        ),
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

class _PersonProfileCard extends StatelessWidget {
  const _PersonProfileCard({
    required this.person,
    required this.onCall,
  });

  final Person person;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final l10n = context.l10n;

    final metaParts = <String>[
      if (person.village != null) person.village!,
      if (person.phone != null) person.phone!,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: semantic.warningContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline,
                color: semantic.onWarningContainer,
                size: 28,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (metaParts.isNotEmpty)
                    Text(
                      metaParts.join(' · '),
                      style: theme.textTheme.bodyLarge,
                    ),
                  if (person.relation != null) ...[
                    if (metaParts.isNotEmpty)
                      const SizedBox(height: AppTokens.space8),
                    StatusPill(
                      label:
                          localizedPersonRelationLabel(l10n, person.relation!),
                      tone: StatusPillTone.neutral,
                    ),
                  ],
                  if (onCall != null) ...[
                    const SizedBox(height: AppTokens.space12),
                    OutlinedButton.icon(
                      onPressed: onCall,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: semantic.positiveContainer,
                        foregroundColor: semantic.onPositiveContainer,
                        side: BorderSide(color: colors.outline),
                      ),
                      icon: const Icon(Icons.call_outlined, size: 20),
                      label: Text(l10n.personHistoryCallButton),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonExchangeSummaryCard extends StatelessWidget {
  const _PersonExchangeSummaryCard({required this.ledger});

  final PersonLedger ledger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final l10n = context.l10n;

    return Card(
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
                    l10n.personHistoryTotalReceived,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    formatRupees(l10n.localeName, ledger.totalReceived),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: semantic.onPositiveContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.personHistoryTotalGiven,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    formatRupees(l10n.localeName, ledger.totalGiven),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LastExchangeLines extends StatelessWidget {
  const _LastExchangeLines({required this.entries});

  final List<PersonEntryWithEvent> entries;

  @override
  Widget build(BuildContext context) {
    PersonEntryWithEvent? lastReceived;
    PersonEntryWithEvent? lastGiven;
    for (final item in entries) {
      if (lastReceived == null &&
          item.entry.direction == EntryDirection.received) {
        lastReceived = item;
      } else if (lastGiven == null &&
          item.entry.direction == EntryDirection.given) {
        lastGiven = item;
      }
      if (lastReceived != null && lastGiven != null) break;
    }

    if (lastReceived == null && lastGiven == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final l10n = context.l10n;

    String formatValue(Entry entry) {
      if (entry.kind == EntryKind.cash) {
        return formatRupees(l10n.localeName, entry.amount);
      }
      final note = entry.giftNote?.trim();
      return (note != null && note.isNotEmpty) ? note : l10n.addEntryKindGift;
    }

    return Padding(
      padding: const EdgeInsets.only(
        top: AppTokens.space12,
        left: AppTokens.space4,
        right: AppTokens.space4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lastReceived != null)
            _ExchangeFactRow(
              icon: Icons.south_west,
              iconColor: semantic.onPositiveContainer,
              text: l10n.personHistoryLastReceived(
                formatValue(lastReceived.entry),
                lastReceived.eventTitle,
                formatEventDate(l10n.localeName, lastReceived.eventDate),
              ),
            ),
          if (lastReceived != null && lastGiven != null)
            const SizedBox(height: AppTokens.space8),
          if (lastGiven != null)
            _ExchangeFactRow(
              icon: Icons.north_east,
              iconColor: colors.secondary,
              text: l10n.personHistoryLastGiven(
                formatValue(lastGiven.entry),
                lastGiven.eventTitle,
                formatEventDate(l10n.localeName, lastGiven.eventDate),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExchangeFactRow extends StatelessWidget {
  const _ExchangeFactRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: AppTokens.space8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineEntryTile extends StatelessWidget {
  const _TimelineEntryTile({
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final PersonEntryWithEvent item;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final entry = item.entry;
    final isCash = entry.kind == EntryKind.cash;
    final isReceived = entry.direction == EntryDirection.received;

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
          child: ConstrainedBox(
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
                          item.eventTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          formatEventDate(l10n.localeName, item.eventDate),
                          style: theme.textTheme.bodyMedium,
                        ),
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
          ),
        ),
      ),
    );
  }
}

class _FunctionPickerSheet extends ConsumerStatefulWidget {
  const _FunctionPickerSheet();

  @override
  ConsumerState<_FunctionPickerSheet> createState() =>
      _FunctionPickerSheetState();
}

class _FunctionPickerSheetState extends ConsumerState<_FunctionPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final eventsAsync = ref.watch(eventsForPersonPickerProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final allEvents = eventsAsync.value ?? const <Event>[];
    final trimmed = _query.trim().toLowerCase();
    final filtered = trimmed.isEmpty
        ? allEvents
        : allEvents
            .where((e) => e.title.toLowerCase().contains(trimmed))
            .toList();

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space24,
          AppTokens.space16,
          AppTokens.space24 + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.personFunctionPickerTitle,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTokens.space12),
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.personFunctionPickerSearchHint,
                prefixIcon: Icon(Icons.search, color: colors.secondary),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: l10n.commonDismissTooltip,
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: Icon(Icons.close, color: colors.onSurfaceVariant),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: eventsAsync.isLoading && !eventsAsync.hasValue
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppTokens.space24),
                        child: AppLoadingIndicator(),
                      ),
                    )
                  : filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTokens.space24,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.personFunctionPickerEmpty,
                                style: theme.textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              if (allEvents.isEmpty) ...[
                                const SizedBox(height: AppTokens.space8),
                                Text(
                                  l10n.personFunctionPickerCreateHint,
                                  style: theme.textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: AppTokens.space8),
                          itemBuilder: (itemContext, index) {
                            final event = filtered[index];
                            final isHosted =
                                event.direction == EventDirection.hosted;
                            final meta = [
                              formatEventDate(l10n.localeName, event.date),
                              if (event.place != null) event.place!,
                            ].join(' · ');

                            return Material(
                              color: colors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusCard,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(event),
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(minHeight: 56),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppTokens.space12,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                event.title,
                                                style:
                                                    theme.textTheme.titleMedium,
                                              ),
                                              const SizedBox(
                                                height: AppTokens.space4,
                                              ),
                                              Text(
                                                meta,
                                                style:
                                                    theme.textTheme.bodyMedium,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: AppTokens.space8),
                                        StatusPill(
                                          label: isHosted
                                              ? l10n
                                                  .functionDirectionHostedShort
                                              : l10n
                                                  .functionDirectionAttendedShort,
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
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
