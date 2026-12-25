import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Visual severity tone for [showAppTopBanner].
enum AppBannerTone {
  info,
  positive,
  warning,
  error,
}

OverlayEntry? _activeTopBannerEntry;

/// Dismisses any currently visible banner immediately.
void dismissAppTopBanner() {
  if (_activeTopBannerEntry?.mounted ?? false) {
    _activeTopBannerEntry!.remove();
  }
  _activeTopBannerEntry = null;
}

/// Displays a floating alert/warning/info banner at the bottom of the screen,
/// positioned cleanly above any bottom action bar or floating bottom nav pill
/// so header actions are never obscured. Replaces any currently visible banner
/// and dismisses automatically after [duration], on tap, or on downward swipe.
void showAppTopBanner(
  BuildContext context, {
  required String message,
  AppBannerTone tone = AppBannerTone.info,
  Duration duration = const Duration(seconds: 3),
  bool aboveBottomBar = true,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  final callerBottomPadding = MediaQuery.paddingOf(context).bottom;
  final dismissLabel = Localizations.of<AppLocalizations>(
        context,
        AppLocalizations,
      )?.commonDismissTooltip ??
      '';

  dismissAppTopBanner();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => _BottomBannerHost(
      message: message,
      tone: tone,
      duration: duration,
      aboveBottomBar: aboveBottomBar,
      callerBottomPadding: callerBottomPadding,
      dismissLabel: dismissLabel,
      actionLabel: actionLabel,
      onAction: onAction,
      onDismissed: () {
        if (_activeTopBannerEntry == entry) {
          _activeTopBannerEntry = null;
        }
        if (entry.mounted) {
          entry.remove();
        }
      },
    ),
  );

  _activeTopBannerEntry = entry;
  overlay.insert(entry);
}

class _BottomBannerHost extends StatefulWidget {
  const _BottomBannerHost({
    required this.message,
    required this.tone,
    required this.duration,
    required this.aboveBottomBar,
    required this.callerBottomPadding,
    required this.dismissLabel,
    this.actionLabel,
    this.onAction,
    required this.onDismissed,
  });

  final String message;
  final AppBannerTone tone;
  final Duration duration;
  final bool aboveBottomBar;
  final double callerBottomPadding;
  final String dismissLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  @override
  State<_BottomBannerHost> createState() => _BottomBannerHostState();
}

class _BottomBannerHostState extends State<_BottomBannerHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  late final Animation<Offset> _slideAnimation = Tween<Offset>(
    begin: const Offset(0, 1.15),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
  );

  Timer? _autoDismissTimer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _autoDismissTimer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _autoDismissTimer?.cancel();
    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final overlayBottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final baseBottom = math.max(
      widget.callerBottomPadding,
      overlayBottomPadding +
          (widget.aboveBottomBar ? 92.0 : AppTokens.space12),
    );
    final bottomOffset = baseBottom + keyboardInset;

    final (Color bg, Color fg, Color border, IconData icon) =
        switch (widget.tone) {
      AppBannerTone.positive => (
          semantic.positiveContainer,
          semantic.onPositiveContainer,
          semantic.positive,
          Icons.check_circle_outline,
        ),
      AppBannerTone.warning => (
          semantic.warningContainer,
          semantic.onWarningContainer,
          semantic.warning,
          Icons.warning_amber_rounded,
        ),
      AppBannerTone.error => (
          colors.errorContainer,
          colors.onErrorContainer,
          colors.error,
          Icons.error_outline,
        ),
      AppBannerTone.info => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          colors.secondary,
          Icons.info_outline,
        ),
    };

    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomOffset,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        child: SlideTransition(
          position: _slideAnimation,
          child: GestureDetector(
            onTap: _dismiss,
            onVerticalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) > 120) {
                _dismiss();
              }
            },
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                  vertical: AppTokens.space12,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  border: Border.all(
                    color: border.withValues(alpha: 0.65),
                    width: 1,
                  ),
                  boxShadow: AppTokens.cardShadows(isDark),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: fg),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.actionLabel != null &&
                        widget.onAction != null) ...[
                      const SizedBox(width: AppTokens.space8),
                      TextButton(
                        onPressed: () {
                          widget.onAction!();
                          _dismiss();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space12,
                          ),
                          foregroundColor: fg,
                        ),
                        child: Text(
                          widget.actionLabel!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: AppTokens.space4),
                    Semantics(
                      button: true,
                      label: widget.dismissLabel,
                      child: Tooltip(
                        message: widget.dismissLabel,
                        excludeFromSemantics: true,
                        child: Icon(Icons.close, size: 20, color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
