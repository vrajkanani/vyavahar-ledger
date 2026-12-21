import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'tactile_press.dart';

/// Option item displayed in [AppDropdownField].
class AppDropdownOption<T> {
  const AppDropdownOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

/// Custom inline frosted-style dark/light dropdown matching the Vevahar Book
/// `dropdown_picker_theme` specification, with `>= 56 dp` rows and checkmarks.
class AppDropdownField<T> extends StatefulWidget {
  const AppDropdownField({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<AppDropdownOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  bool _isOpen = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selected = widget.options.firstWhere(
      (opt) => opt.value == widget.value,
      orElse: () => widget.options.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          expanded: _isOpen,
          label: selected.label,
          child: TactilePressEffect(
            pressed: _pressed,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            scaleWhenPressed: 0.985,
            child: Material(
              color: colors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                side: BorderSide(
                  color: _isOpen ? colors.secondary : colors.outline,
                  width: _isOpen ? 1.5 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => _isOpen = !_isOpen),
                onHighlightChanged: (v) => setState(() => _pressed = v),
                child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16,
                    vertical: AppTokens.space12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          selected.icon,
                          size: 20,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: Text(
                          selected.label,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Icon(
                        _isOpen ? Icons.expand_less : Icons.expand_more,
                        size: 24,
                        color: colors.secondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _isOpen
              ? Padding(
                  padding: const EdgeInsets.only(top: AppTokens.space8),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius:
                          BorderRadius.circular(AppTokens.radiusCard),
                      border: Border.all(
                        color: colors.outlineVariant,
                        width: 1,
                      ),
                      boxShadow: AppTokens.cardShadows(isDark),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < widget.options.length; i++) ...[
                          if (i > 0) const Divider(),
                          _DropdownOptionRow<T>(
                            option: widget.options[i],
                            selected: widget.options[i].value == widget.value,
                            onTap: () {
                              setState(() => _isOpen = false);
                              widget.onChanged(widget.options[i].value);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _DropdownOptionRow<T> extends StatelessWidget {
  const _DropdownOptionRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppDropdownOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      selected: selected,
      button: true,
      label: option.label,
      child: Material(
        color: selected
            ? colors.surfaceContainerHigh.withValues(alpha: 0.7)
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space12,
              ),
              child: Row(
                children: [
                  Icon(
                    option.icon,
                    size: 22,
                    color: colors.secondary,
                  ),
                  const SizedBox(width: AppTokens.space16),
                  Expanded(
                    child: Text(
                      option.label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: AppTokens.space12),
                    Icon(
                      Icons.check,
                      size: 22,
                      color: colors.secondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
