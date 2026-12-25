import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'tactile_press.dart';

/// Option item displayed in a [SegmentedTabBar].
class SegmentedTabOption<T> {
  const SegmentedTabOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Tactile pill-shaped segmented toggle (`>= 56 dp` tall) with a smooth
/// horizontally sliding active pill thumb matching the bottom navigation bar.
class SegmentedTabBar<T> extends StatelessWidget {
  const SegmentedTabBar({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<SegmentedTabOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final count = options.length;
    final selectedIndex = options.indexWhere((o) => o.value == selectedValue);
    final safeIndex = selectedIndex < 0 ? 0 : selectedIndex;

    // Alignment x runs from -1.0 (first option) to +1.0 (last option).
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * safeIndex) / (count - 1);
    final pillRadius = BorderRadius.circular(AppTokens.radiusPill);
    final activeBg =
        colors.primary.withValues(alpha: isDark ? 0.30 : 0.16);
    final activeBorder =
        colors.primary.withValues(alpha: isDark ? 0.70 : 0.45);

    return Container(
      padding: const EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: pillRadius,
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: count == 0 ? 1.0 : 1.0 / count,
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: activeBg,
                    borderRadius: pillRadius,
                    border: Border.all(color: activeBorder, width: 1.5),
                    boxShadow: AppTokens.cardShadows(isDark),
                  ),
                ),
              ),
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: _SegmentButton(
                      option: options[i],
                      selected: options[i].value == selectedValue,
                      compact: count >= 3,
                      onTap: () => onChanged(options[i].value),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton<T> extends StatefulWidget {
  const _SegmentButton({
    required this.option,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final SegmentedTabOption<T> option;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_SegmentButton<T>> createState() => _SegmentButtonState<T>();
}

class _SegmentButtonState<T> extends State<_SegmentButton<T>> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = widget.selected;
    final fg = selected ? colors.onPrimaryContainer : colors.onSurfaceVariant;
    final pillRadius = BorderRadius.circular(AppTokens.radiusPill);

    return Semantics(
      selected: selected,
      button: true,
      label: widget.option.label,
      child: TactilePressEffect(
        pressed: _pressed,
        borderRadius: pillRadius,
        child: Material(
          color: Colors.transparent,
          borderRadius: pillRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: pillRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      widget.compact ? AppTokens.space8 : AppTokens.space12,
                  vertical: AppTokens.space8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.option.icon != null) ...[
                      Icon(widget.option.icon, size: 20, color: fg),
                      const SizedBox(width: AppTokens.space8),
                    ],
                    Flexible(
                      child: Text(
                        widget.option.label,
                        textAlign: TextAlign.center,
                        style: (widget.compact
                                ? theme.textTheme.labelMedium
                                : theme.textTheme.labelLarge)
                            ?.copyWith(
                          color: fg,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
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
