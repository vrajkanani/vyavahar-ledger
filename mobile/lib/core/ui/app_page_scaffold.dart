import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'glass_surface.dart';
import 'language_menu_button.dart';
import 'tactile_press.dart';

/// Sliver-based page scaffold with an iOS-style scrolling large title, a
/// compact header that reveals a frosted [GlassSurface] and centered title
/// only after scrolling past [scrollThreshold], and automatic clearance above
/// any ancestor bottom navigation bar, [bottomBar], or [floatingActionButton].
class AppPageScaffold extends StatefulWidget {
  const AppPageScaffold({
    super.key,
    required this.title,
    this.titleSubtitle,
    required this.slivers,
    this.leading,
    this.actions,
    this.bottomBar,
    this.floatingActionButton,
    this.showLanguageAction = true,
    this.scrollThreshold = 40.0,
    this.scrollController,
    this.onRefresh,
  });

  final String title;
  final String? titleSubtitle;
  final List<Widget> slivers;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final bool showLanguageAction;
  final double scrollThreshold;
  final ScrollController? scrollController;
  final Future<void> Function()? onRefresh;

  @override
  State<AppPageScaffold> createState() => _AppPageScaffoldState();
}

class _AppPageScaffoldState extends State<AppPageScaffold> {
  ScrollController? _ownedScrollController;
  bool _isScrolled = false;

  ScrollController get _scrollController =>
      widget.scrollController ?? (_ownedScrollController ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant AppPageScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      (oldWidget.scrollController ?? _ownedScrollController)
          ?.removeListener(_onScroll);
      _scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _ownedScrollController?.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final next = _scrollController.offset > widget.scrollThreshold;
    if (next != _isScrolled) {
      setState(() => _isScrolled = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outerPadding = MediaQuery.paddingOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    // 64 dp keeps 48 dp circular/pill controls concentrically inset by 8 dp on
    // top, bottom, left, and right inside the rounded glass pill.
    final compactBarHeight = (64.0 * textScale.clamp(1.0, 1.35)).ceilToDouble();

    final effectiveActions = <Widget>[
      ...?widget.actions,
      if (widget.showLanguageAction) const LanguageMenuButton(),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      bottomNavigationBar: widget.bottomBar,
      body: Builder(
        builder: (bodyContext) {
          // Combining outerPadding.bottom (e.g. HomeShellScreen floating navbar)
          // with bodyPadding.bottom (e.g. this Scaffold's bottomBar) ensures
          // content and any floatingActionButton stay clear of every bar.
          final bodyPadding = MediaQuery.paddingOf(bodyContext);
          final topInset = math.max(outerPadding.top, bodyPadding.top);
          final bottomClearance =
              math.max(outerPadding.bottom, bodyPadding.bottom);
          final fabReserve = widget.floatingActionButton != null ? 88.0 : 0.0;

          final scrollView = CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppTokens.space16 + AppTokens.space4,
                    topInset + compactBarHeight + AppTokens.space12,
                    AppTokens.space16 + AppTokens.space4,
                    AppTokens.space16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.displaySmall,
                      ),
                      if (widget.titleSubtitle != null) ...[
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          widget.titleSubtitle!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ...widget.slivers,
              SliverToBoxAdapter(
                child: SizedBox(
                  height: bottomClearance + fabReserve + AppTokens.space24,
                ),
              ),
            ],
          );

          final bodyScroll = widget.onRefresh == null
              ? scrollView
              : RefreshIndicator(
                  color: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surfaceContainer,
                  edgeOffset: topInset + compactBarHeight + AppTokens.space8,
                  onRefresh: widget.onRefresh!,
                  child: scrollView,
                );

          return Stack(
            children: [
              bodyScroll,
              if (widget.floatingActionButton != null)
                Positioned(
                  right: AppTokens.space16,
                  bottom: bottomClearance + AppTokens.space16,
                  child: widget.floatingActionButton!,
                ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space16,
                      vertical: AppTokens.space8,
                    ),
                    child: SizedBox(
                      height: compactBarHeight,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: _isScrolled
                                ? GlassSurface(
                                    key: const ValueKey('compact_glass_header'),
                                    borderRadius: BorderRadius.circular(
                                      AppTokens.radiusPill,
                                    ),
                                    child: const SizedBox.expand(),
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey('compact_transparent_header'),
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.space8,
                            ),
                            child: Row(
                              children: [
                                _HeaderLeadingSlot(
                                  leading: widget.leading,
                                ),
                                if (widget.leading != null)
                                  const SizedBox(width: AppTokens.space8),
                                Expanded(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    child: _isScrolled
                                        ? Align(
                                            key: const ValueKey('compact_title'),
                                            alignment: widget.leading == null
                                                ? Alignment.centerLeft
                                                : Alignment.center,
                                            child: Text(
                                              widget.title,
                                              style: theme.textTheme.titleMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: widget.leading == null
                                                  ? TextAlign.start
                                                  : TextAlign.center,
                                            ),
                                          )
                                        : const SizedBox.shrink(
                                            key: ValueKey(
                                              'compact_title_hidden',
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: AppTokens.space8),
                                _HeaderActionsSlot(actions: effectiveActions),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderLeadingSlot extends StatelessWidget {
  const _HeaderLeadingSlot({required this.leading});

  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    if (leading != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Center(child: leading),
      );
    }
    return const SizedBox(width: AppTokens.space12);
  }
}

class _HeaderActionsSlot extends StatelessWidget {
  const _HeaderActionsSlot({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return const SizedBox(width: 48);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: AppTokens.space4),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(child: actions[i]),
          ),
        ],
      ],
    );
  }
}

/// Circular pill icon button styled for [AppPageScaffold] leading/actions.
class AppCircleIconButton extends StatefulWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.iconSize = 24,
    this.color,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final double iconSize;
  final Color? color;

  @override
  State<AppCircleIconButton> createState() => _AppCircleIconButtonState();
}

class _AppCircleIconButtonState extends State<AppCircleIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTokens.radiusPill);

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        excludeFromSemantics: true,
        child: TactilePressEffect(
          pressed: _pressed,
          borderRadius: radius,
          child: Material(
            color: colors.surfaceContainerHigh,
            shape: CircleBorder(
              side: BorderSide(color: colors.outlineVariant, width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (v) => setState(() => _pressed = v),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  widget.icon,
                  size: widget.iconSize,
                  color: widget.color ?? colors.secondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
