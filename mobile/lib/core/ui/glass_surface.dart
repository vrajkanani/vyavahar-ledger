import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'glass_controller.dart';

/// Performance-safe frosted glass surface allowed only on the floating bottom
/// navigation bar, the scrolled compact header, and a bottom primary action bar.
///
/// ### Tint opacity and WCAG AA contrast (4.5:1)
/// In light mode, a white gradient tint (`0.72` at top to `0.62` at bottom,
/// ~67% average alpha) over our white + soft pastel background yields >= 15:1
/// contrast with `#1C1B1A` text, and even over a solid `#8C2F0E` rust card
/// scrolling underneath still keeps `#1C1B1A` text above ~9:1 contrast.
/// In dark mode, `#1C1A18` at `0.78`–`0.72` alpha keeps `#F5F1EE` text above
/// 8:1 contrast.
///
/// When [glassEnabledProvider] is `false`, renders an opaque solid surface with
/// the exact same border, shadow, padding, and size, and no [BackdropFilter].
class GlassSurface extends ConsumerWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppTokens.radiusCard),
    ),
    this.padding,
    this.enabled,
  });

  /// Fixed moderate blur sigma (never animated).
  static const double blurSigma = 18.0;

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;

  /// Optional test/override flag. When `null`, reads [glassEnabledProvider].
  final bool? enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool glassActive = enabled ?? ref.watch<bool>(glassEnabledProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final shadowColor =
        isDark ? AppTokens.softShadowDark : AppTokens.softShadowLight;

    final Decoration surfaceDecoration;
    if (!glassActive) {
      surfaceDecoration = BoxDecoration(
        color: isDark ? AppTokens.darkGlassBase : AppTokens.lightCard,
        borderRadius: borderRadius,
      );
    } else if (isDark) {
      surfaceDecoration = BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTokens.darkGlassBase.withValues(alpha: 0.86),
            AppTokens.darkGlassBase.withValues(alpha: 0.78),
          ],
        ),
      );
    } else {
      surfaceDecoration = BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.78),
            Colors.white.withValues(alpha: 0.62),
          ],
        ),
      );
    }

    final borderGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: glassActive
          ? (isDark
              ? [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.04),
                ]
              : [
                  Colors.white.withValues(alpha: 0.85),
                  Colors.white.withValues(alpha: 0.25),
                ])
          : (isDark
              ? [
                  AppTokens.darkOutlineVariant,
                  AppTokens.darkCardBorder,
                ]
              : [
                  AppTokens.lightCardBorder,
                  AppTokens.lightCardBorder,
                ]),
    );

    final innerContent = CustomPaint(
      foregroundPainter: _RoundedGradientBorderPainter(
        borderRadius: borderRadius,
        gradient: borderGradient,
      ),
      child: DecoratedBox(
        decoration: surfaceDecoration,
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: glassActive
              ? BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: innerContent,
                )
              : innerContent,
        ),
      ),
    );
  }
}

class _RoundedGradientBorderPainter extends CustomPainter {
  const _RoundedGradientBorderPainter({
    required this.borderRadius,
    required this.gradient,
  });

  final BorderRadius borderRadius;
  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = gradient.createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _RoundedGradientBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.gradient != gradient;
  }
}
