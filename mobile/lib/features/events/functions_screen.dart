import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/formatters.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_loading_indicator.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/segmented_tab_bar.dart';
import '../../core/ui/status_pill.dart';
import '../../core/ui/tactile_press.dart';
import '../../data/app_database.dart';
import '../../data/repositories/events_repository.dart';
import 'events_providers.dart';

enum _FunctionsTimeframe {
  upcoming,
  past,
}

/// Functions tab showing finger-tracking swipeable, pill-segmented Upcoming and
/// Past family functions with single-query summary counts, totals, and FAB.
class FunctionsScreen extends ConsumerStatefulWidget {
  const FunctionsScreen({super.key});

  @override
  ConsumerState<FunctionsScreen> createState() => _FunctionsScreenState();
}

class _FunctionsScreenState extends ConsumerState<FunctionsScreen>
    with SingleTickerProviderStateMixin {
  _FunctionsTimeframe _selectedTab = _FunctionsTimeframe.upcoming;

  late final AnimationController _slideController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  Animation<double>? _offsetAnimation;
  final ValueNotifier<double> _dragOffset = ValueNotifier<double>(0.0);
  late final Listenable _slideListenable =
      Listenable.merge([_slideController, _dragOffset]);

  @override
  void dispose() {
    _slideController.dispose();
    _dragOffset.dispose();
    super.dispose();
  }

  double get _currentOffset => _offsetAnimation?.value ?? _dragOffset.value;

  void _animateToZero({required double fromOffset}) {
    _slideController.stop();
    _offsetAnimation = Tween<double>(begin: fromOffset, end: 0.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _dragOffset.value = 0.0;
    _slideController.forward(from: 0.0);
  }

  void _switchTab(_FunctionsTimeframe next, {bool fromSwipe = false}) {
    if (next == _selectedTab) {
      _animateToZero(fromOffset: _currentOffset);
      return;
    }
    final width = MediaQuery.sizeOf(context).width;
    final enteringFromRight = next == _FunctionsTimeframe.past;
    final startOffset =
        enteringFromRight ? width * (fromSwipe ? 0.36 : 0.22) : -width * (fromSwipe ? 0.36 : 0.22);

    setState(() {
      _selectedTab = next;
    });
    _animateToZero(fromOffset: startOffset);
  }

  void _onDragStart(DragStartDetails details) {
    final current = _currentOffset;
    _slideController.stop();
    _offsetAnimation = null;
    _dragOffset.value = current;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _slideController.stop();
    _offsetAnimation = null;

    final width = MediaQuery.sizeOf(context).width;
    final maxDrag = width * 0.45;
    final dx = details.delta.dx;
    final current = _dragOffset.value;

    // Gentle rubber-band damping when dragging past the edge tab.
    final atLeftEdge =
        _selectedTab == _FunctionsTimeframe.upcoming && (current + dx) > 0;
    final atRightEdge =
        _selectedTab == _FunctionsTimeframe.past && (current + dx) < 0;
    final dampedDelta = (atLeftEdge || atRightEdge) ? dx * 0.25 : dx;

    _dragOffset.value = (current + dampedDelta).clamp(-maxDrag, maxDrag);
  }

  void _onDragEnd(DragEndDetails details) {
    final width = MediaQuery.sizeOf(context).width;
    final v = details.primaryVelocity ?? 0.0;
    final offset = _dragOffset.value;
    final threshold = (width * 0.08).clamp(24.0, 42.0);

    if (_selectedTab == _FunctionsTimeframe.upcoming &&
        (v < -120 || offset < -threshold)) {
      _switchTab(_FunctionsTimeframe.past, fromSwipe: true);
    } else if (_selectedTab == _FunctionsTimeframe.past &&
        (v > 120 || offset > threshold)) {
      _switchTab(_FunctionsTimeframe.upcoming, fromSwipe: true);
    } else {
      _animateToZero(fromOffset: offset);
    }
  }

  void _onDragCancel() {
    if (_dragOffset.value != 0.0) {
      _animateToZero(fromOffset: _dragOffset.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final upcomingAsync = ref.watch(upcomingEventsWithSummaryProvider);
    final pastAsync = ref.watch(pastEventsWithSummaryProvider);

    final hasItems = (upcomingAsync.value?.isNotEmpty ?? false) ||
        (pastAsync.value?.isNotEmpty ?? false);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragStart: hasItems ? _onDragStart : null,
      onHorizontalDragUpdate: hasItems ? _onDragUpdate : null,
      onHorizontalDragEnd: hasItems ? _onDragEnd : null,
      onHorizontalDragCancel: hasItems ? _onDragCancel : null,
      child: AppPageScaffold(
        title: l10n.navFunctions,
        onRefresh: () async {
          ref.invalidate(upcomingEventsWithSummaryProvider);
          ref.invalidate(pastEventsWithSummaryProvider);
          try {
            await Future.wait([
              ref.read(upcomingEventsWithSummaryProvider.future),
              ref.read(pastEventsWithSummaryProvider.future),
            ]);
          } catch (_) {
            // Stream errors are already rendered cleanly in the sliver state.
          }
        },
        floatingActionButton: hasItems
            ? FloatingActionButton(
                heroTag: 'functions_fab',
                tooltip: l10n.functionsCreateButton,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: const CircleBorder(),
                onPressed: () => context.push(AppRoutes.eventCreate),
                child: const Icon(Icons.add, size: 28),
              )
            : null,
        slivers: _buildSlivers(context, upcomingAsync, pastAsync),
      ),
    );
  }

  List<Widget> _buildSlivers(
    BuildContext context,
    AsyncValue<List<EventWithSummary>> upcomingAsync,
    AsyncValue<List<EventWithSummary>> pastAsync,
  ) {
    final l10n = context.l10n;
    if ((upcomingAsync.isLoading && !upcomingAsync.hasValue) ||
        (pastAsync.isLoading && !pastAsync.hasValue)) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: AppLoadingIndicator()),
        ),
      ];
    }

    if (upcomingAsync.hasError || pastAsync.hasError) {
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

    final upcoming = upcomingAsync.value ?? const <EventWithSummary>[];
    final past = pastAsync.value ?? const <EventWithSummary>[];

    if (upcoming.isEmpty && past.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppTokens.space32),
            child: EmptyState(
              icon: Icons.celebration_outlined,
              title: l10n.functionsEmptyTitle,
              description: l10n.functionsEmptyMessage,
              actionLabel: l10n.functionsCreateButton,
              onAction: () => context.push(AppRoutes.eventCreate),
            ),
          ),
        ),
      ];
    }

    final visibleEvents =
        _selectedTab == _FunctionsTimeframe.upcoming ? upcoming : past;

    final rows = <_FunctionsRow>[
      _SegmentedTabRow(
        selected: _selectedTab,
        upcomingCount: upcoming.length,
        pastCount: past.length,
      ),
      if (visibleEvents.isEmpty)
        const _TabEmptyRow()
      else
        for (final item in visibleEvents) _EventCardRow(item),
    ];

    Widget wrapSwipeSlide(Widget child) {
      return AnimatedBuilder(
        animation: _slideListenable,
        builder: (context, inner) => Transform.translate(
          offset: Offset(_currentOffset, 0),
          child: inner,
        ),
        child: child,
      );
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        sliver: SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            return switch (row) {
              _SegmentedTabRow(
                :final selected,
                :final upcomingCount,
                :final pastCount,
              ) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space16),
                  child: SegmentedTabBar<_FunctionsTimeframe>(
                    selectedValue: selected,
                    onChanged: _switchTab,
                    options: [
                      SegmentedTabOption(
                        value: _FunctionsTimeframe.upcoming,
                        label:
                            '${l10n.functionsUpcomingSection} ($upcomingCount)',
                      ),
                      SegmentedTabOption(
                        value: _FunctionsTimeframe.past,
                        label: '${l10n.functionsPastSection} ($pastCount)',
                      ),
                    ],
                  ),
                ),
              _TabEmptyRow() => wrapSwipeSlide(
                  Padding(
                    padding: const EdgeInsets.only(top: AppTokens.space24),
                    child: EmptyState(
                      icon: Icons.event_note_outlined,
                      title: l10n.functionsEmptyTitle,
                      description: l10n.functionsEmptyMessage,
                    ),
                  ),
                ),
              _EventCardRow(:final summary) => wrapSwipeSlide(
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space12),
                    child: _FunctionCard(
                      summary: summary,
                      onTap: () =>
                          context.push(AppRoutes.eventDetail(summary.event.id)),
                    ),
                  ),
                ),
            };
          },
        ),
      ),
    ];
  }
}

sealed class _FunctionsRow {
  const _FunctionsRow();
}

final class _SegmentedTabRow extends _FunctionsRow {
  const _SegmentedTabRow({
    required this.selected,
    required this.upcomingCount,
    required this.pastCount,
  });

  final _FunctionsTimeframe selected;
  final int upcomingCount;
  final int pastCount;
}

final class _TabEmptyRow extends _FunctionsRow {
  const _TabEmptyRow();
}

final class _EventCardRow extends _FunctionsRow {
  const _EventCardRow(this.summary);
  final EventWithSummary summary;
}

class _FunctionCard extends StatefulWidget {
  const _FunctionCard({
    required this.summary,
    required this.onTap,
  });

  final EventWithSummary summary;
  final VoidCallback onTap;

  @override
  State<_FunctionCard> createState() => _FunctionCardState();
}

class _FunctionCardState extends State<_FunctionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final l10n = context.l10n;
    final event = widget.summary.event;
    final isHosted = event.direction == EventDirection.hosted;
    final dateText = formatEventDate(l10n.localeName, event.date);
    final subtitleText =
        event.place != null ? '$dateText • ${event.place!}' : dateText;

    final badgeBg = isHosted ? semantic.positive : colors.primary;
    final badgeFg = isHosted ? semantic.onPositive : colors.onPrimary;
    final cardRadius = BorderRadius.circular(AppTokens.radiusCard);

    return TactilePressEffect(
      pressed: _pressed,
      borderRadius: cardRadius,
      scaleWhenPressed: 0.985,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        eventTypeIcon(event.type),
                        size: 28,
                        color: badgeFg,
                      ),
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            subtitleText,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space16),
                const Divider(),
                const SizedBox(height: AppTokens.space12),
                if (isHosted) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: StatusPill(
                          label: l10n.functionDirectionHostedShort,
                          tone: StatusPillTone.positive,
                          icon: Icons.home_outlined,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Text(
                        l10n.functionEntryCount(widget.summary.entryCount),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.functionTotalCashReceived,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Text(
                        formatRupees(l10n.localeName, widget.summary.totalCash),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: semantic.onPositiveContainer,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ] else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: StatusPill(
                          label: l10n.functionDirectionAttendedShort,
                          tone: StatusPillTone.warning,
                          icon: Icons.directions_walk,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Icon(
                        Icons.chevron_right,
                        size: 24,
                        color: colors.secondary,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
