import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Visual severity tone for [showAppTopBanner].
enum AppBannerTone {
  info,
  warning,
  error,
}

OverlayEntry? _activeTopBannerEntry;

/// Displays an alert/warning/info notification anchored at the top of the
/// screen (below the status bar safe area). Replaces any currently visible top
/// banner and dismisses automatically after [duration] or on tap / swipe up.
void showAppTopBanner(
  BuildContext context, {
  required String message,
  AppBannerTone tone = AppBannerTone.info,
  Duration duration = const Duration(seconds: 3),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  if (_activeTopBannerEntry?.mounted ?? false) {
    _activeTopBannerEntry!.remove();
  }
  _activeTopBannerEntry = null;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => _TopBannerHost(
      message: message,
      tone: tone,
      duration: duration,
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

class _TopBannerHost extends StatefulWidget {
  const _TopBannerHost({
    required this.message,
    required this.tone,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final AppBannerTone tone;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_TopBannerHost> createState() => _TopBannerHostState();
}

class _TopBannerHostState extends State<_TopBannerHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  late final Animation<Offset> _slideAnimation = Tween<Offset>(
    begin: const Offset(0, -1.15),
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

    final (Color bg, Color fg, Color border, IconData icon) =
        switch (widget.tone) {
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
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space16,
            AppTokens.space8,
            AppTokens.space16,
            0,
          ),
          child: SlideTransition(
            position: _slideAnimation,
            child: GestureDetector(
              onTap: _dismiss,
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -120) {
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
                      const SizedBox(width: AppTokens.space8),
                      Icon(Icons.close, size: 20, color: fg),
                    ],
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
