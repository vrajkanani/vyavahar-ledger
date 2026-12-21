import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Static background with a solid base and subtle corner radial gradient glows,
/// painted once inside a [RepaintBoundary] so [GlassSurface] has tonal depth.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            willChange: false,
            painter: _AmbientBlobPainter(isDark: isDark),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientBlobPainter extends CustomPainter {
  const _AmbientBlobPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = isDark ? AppTokens.darkBackground : AppTokens.lightBackground;
    canvas.drawRect(Offset.zero & size, basePaint);

    final shortest = size.shortestSide;
    if (shortest <= 0) return;

    if (isDark) {
      _drawBlob(
        canvas,
        center: Offset(size.width * 0.14, size.height * 0.08),
        radius: shortest * 0.85,
        color: AppTokens.blobSlateDark,
      );
      _drawBlob(
        canvas,
        center: Offset(size.width * 0.88, size.height * 0.85),
        radius: shortest * 0.80,
        color: AppTokens.blobSkyDark,
      );
    } else {
      _drawBlob(
        canvas,
        center: Offset(size.width * 0.12, size.height * 0.08),
        radius: shortest * 0.85,
        color: AppTokens.blobSlateLight,
      );
      _drawBlob(
        canvas,
        center: Offset(size.width * 0.92, size.height * 0.28),
        radius: shortest * 0.78,
        color: AppTokens.blobSkyLight,
      );
      _drawBlob(
        canvas,
        center: Offset(size.width * 0.18, size.height * 0.88),
        radius: shortest * 0.82,
        color: AppTokens.blobLavenderLight,
      );
    }
  }

  void _drawBlob(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
        stops: const [0.0, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AmbientBlobPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
