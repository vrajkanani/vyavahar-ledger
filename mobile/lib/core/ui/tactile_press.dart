import 'package:material_ui/material_ui.dart';

/// Wraps an interactive surface to give a subtle press scale (`0.97`) and
/// shadow glow on touch without interfering with tap gesture recognizers.
class TactilePressEffect extends StatelessWidget {
  const TactilePressEffect({
    super.key,
    required this.pressed,
    required this.borderRadius,
    required this.child,
    this.scaleWhenPressed = 0.975,
  });

  final bool pressed;
  final BorderRadius borderRadius;
  final Widget child;
  final double scaleWhenPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedScale(
      scale: pressed ? scaleWhenPressed : 1.0,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: pressed
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: isDark ? 0.36 : 0.24),
                    blurRadius: 12,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: child,
      ),
    );
  }
}
