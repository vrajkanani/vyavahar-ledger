import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/ui/app_background.dart';
import '../../core/ui/glass_surface.dart';
import '../../core/ui/tactile_press.dart';

/// Root scaffold hosting the floating glass pill bottom navigation bar.
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      (
        label: l10n.navFunctions,
        icon: Icons.celebration_outlined,
        selectedIcon: Icons.celebration,
      ),
      (
        label: l10n.navPeople,
        icon: Icons.people_outline,
        selectedIcon: Icons.people,
      ),
      (
        label: l10n.navSettings,
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
      ),
    ];

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(
            AppTokens.space16,
            0,
            AppTokens.space16,
            AppTokens.space12,
          ),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            padding: const EdgeInsets.all(AppTokens.space4),
            child: Row(
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavPillItem(
                      label: destinations[i].label,
                      icon: destinations[i].icon,
                      selectedIcon: destinations[i].selectedIcon,
                      isSelected: navigationShell.currentIndex == i,
                      onTap: () {
                        navigationShell.goBranch(
                          i,
                          initialLocation: i == navigationShell.currentIndex,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPillItem extends StatefulWidget {
  const _NavPillItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_NavPillItem> createState() => _NavPillItemState();
}

class _NavPillItemState extends State<_NavPillItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = widget.isSelected;

    // Translucent slate/primary pill so the frosted glass remains visible while
    // clearly highlighting the active tab.
    final activeBg = isDark
        ? colors.secondaryContainer.withValues(alpha: 0.85)
        : colors.primary.withValues(alpha: 0.16);
    final activeBorder = isDark
        ? colors.outlineVariant.withValues(alpha: 0.70)
        : colors.primary.withValues(alpha: 0.40);
    final activeForeground =
        isDark ? colors.onSecondaryContainer : colors.primary;
    final foreground =
        isSelected ? activeForeground : colors.onSurfaceVariant;
    final pillRadius = BorderRadius.circular(AppTokens.radiusPill);

    return Semantics(
      selected: isSelected,
      button: true,
      label: widget.label,
      child: TactilePressEffect(
        pressed: _pressed,
        borderRadius: pillRadius,
        child: Material(
          color: isSelected ? activeBg : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: pillRadius,
            side: isSelected
                ? BorderSide(color: activeBorder, width: 1)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: pillRadius,
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: double.infinity,
                minHeight: 56,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space8,
                  vertical: AppTokens.space8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSelected ? widget.selectedIcon : widget.icon,
                      size: 26,
                      color: foreground,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: foreground,
                        height: 1.2,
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
