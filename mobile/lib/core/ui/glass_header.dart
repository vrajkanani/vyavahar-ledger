import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'glass_surface.dart';

/// Floating glass bottom action bar holding a single solid primary button, or
/// an optional secondary + primary pair, styled as a rounded capsule pill.
class GlassBottomActionBar extends StatelessWidget {
  const GlassBottomActionBar({
    super.key,
    required this.child,
    this.secondaryChild,
  });

  final Widget child;
  final Widget? secondaryChild;

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    const pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusPill)),
    );

    final pillThemedContent = Theme(
      data: baseTheme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: baseTheme.filledButtonTheme.style?.copyWith(
            shape: const WidgetStatePropertyAll(pillShape),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: baseTheme.outlinedButtonTheme.style?.copyWith(
            shape: const WidgetStatePropertyAll(pillShape),
          ),
        ),
      ),
      child: secondaryChild == null
          ? SizedBox(
              width: double.infinity,
              child: child,
            )
          : Row(
              children: [
                Expanded(child: secondaryChild!),
                const SizedBox(width: AppTokens.space8),
                Expanded(child: child),
              ],
            ),
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppTokens.space16,
        0,
        AppTokens.space16,
        AppTokens.space12,
      ),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        padding: const EdgeInsets.all(AppTokens.space8),
        child: pillThemedContent,
      ),
    );
  }
}
