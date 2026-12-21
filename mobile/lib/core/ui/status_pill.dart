import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Semantic tone for [StatusPill].
enum StatusPillTone {
  positive,
  warning,
  neutral,
  primary,
}

/// High-contrast semantic status pill pairing a container tint, clear icon,
/// and short label (never relying on color alone).
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.tabularNumbers = false,
  });

  final String label;
  final StatusPillTone tone;
  final IconData? icon;
  final bool tabularNumbers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);

    final (Color bg, Color fg) = switch (tone) {
      StatusPillTone.positive => (
          semantic.positiveContainer,
          semantic.onPositiveContainer,
        ),
      StatusPillTone.warning => (
          semantic.warningContainer,
          semantic.onWarningContainer,
        ),
      StatusPillTone.neutral => (
          colors.surfaceContainer,
          colors.onSurfaceVariant,
        ),
      StatusPillTone.primary => (
          colors.primary,
          colors.onPrimary,
        ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space4 + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: AppTokens.space4 + 2),
            ],
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontFeatures: tabularNumbers
                      ? const [FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
