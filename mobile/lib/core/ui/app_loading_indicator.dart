import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'app_background.dart';
import 'glass_controller.dart';

/// Simple, calm circular ring loading animation aligned with Vevahar Book
/// tokens. Draws a subtle circular track and rounded-cap rotating arc inside a
/// [RepaintBoundary] (no `Opacity` or `ShaderMask`) and respects
/// reduced-motion settings.
class AppLoadingIndicator extends StatefulWidget {
  const AppLoadingIndicator({
    super.key,
    this.compact = false,
    this.color,
    this.semanticsLabel,
  });

  /// Uses a smaller ring suitable for inline buttons (e.g. a saving button).
  final bool compact;

  /// Optional arc color override. Defaults to `colorScheme.primary`.
  final Color? color;

  /// Optional accessibility label for screen readers.
  final String? semanticsLabel;

  @override
  State<AppLoadingIndicator> createState() => _AppLoadingIndicatorState();
}

class _AppLoadingIndicatorState extends State<AppLoadingIndicator>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller?.dispose();
      _controller = null;
    } else {
      final controller = _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      );
      if (!controller.isAnimating) {
        controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final arcColor = widget.color ?? colors.primary;
    final trackColor = arcColor.withValues(alpha: 0.22);
    final size = widget.compact ? 20.0 : 34.0;
    final strokeWidth = widget.compact ? 2.4 : 3.2;
    final controller = _controller;

    Widget buildRing(double progress) {
      return CustomPaint(
        size: Size.square(size),
        painter: _CircleLoaderPainter(
          progress: progress,
          arcColor: arcColor,
          trackColor: trackColor,
          strokeWidth: strokeWidth,
        ),
      );
    }

    final content = RepaintBoundary(
      child: controller == null
          ? buildRing(0.15)
          : AnimatedBuilder(
              animation: controller,
              builder: (context, _) => buildRing(controller.value),
            ),
    );

    if (widget.semanticsLabel == null) {
      return content;
    }
    return Semantics(
      label: widget.semanticsLabel,
      child: ExcludeSemantics(child: content),
    );
  }
}

class _CircleLoaderPainter extends CustomPainter {
  const _CircleLoaderPainter({
    required this.progress,
    required this.arcColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color arcColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final startAngle = (progress * 2 * math.pi) - (math.pi / 2);
    const sweepAngle = math.pi * 0.65;
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _CircleLoaderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arcColor != arcColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Full-screen loading view with a soft blurred background (respecting the
/// Settings **Glass effect** toggle) and a centered simple circular loader.
class AppLoadingScreen extends ConsumerWidget {
  const AppLoadingScreen({
    super.key,
    this.semanticsLabel,
  });

  final String? semanticsLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final glassEnabled = ref.watch(glassEnabledProvider);

    final scrimColor = isDark
        ? colors.surface.withValues(alpha: glassEnabled ? 0.45 : 0.90)
        : colors.surface.withValues(alpha: glassEnabled ? 0.48 : 0.92);

    final loaderBadge = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.outlineVariant,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: AppLoadingIndicator(semanticsLabel: semanticsLabel),
      ),
    );

    final overlay = ColoredBox(
      color: scrimColor,
      child: Center(child: loaderBadge),
    );

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: glassEnabled
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                child: overlay,
              )
            : overlay,
      ),
    );
  }
}
