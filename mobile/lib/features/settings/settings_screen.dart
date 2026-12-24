import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/text_scale_controller.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/ui/app_page_scaffold.dart';
import '../../core/ui/glass_controller.dart';
import '../../core/ui/grouped_inset_card.dart';

/// Reads the installed app version string from platform package metadata.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
});

/// iOS-style grouped Settings tab (Appearance and About).
///
/// Language selection lives in the top-right `LanguageMenuButton` on every
/// screen header, so there is no duplicate Language section here.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    final currentTheme =
        ref.watch(themeControllerProvider).value ?? AppThemePreference.dark;
    final currentTextScale =
        ref.watch(textScaleControllerProvider).value ??
            AppTextScalePreference.medium;
    final glassEnabled = ref.watch(glassEnabledProvider);
    final appVersion = ref.watch(appVersionProvider).value ?? '';
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    final effectiveIsDark = switch (currentTheme) {
      AppThemePreference.light => false,
      AppThemePreference.dark => true,
      AppThemePreference.system => platformDark,
    };
    final isAutomatic = currentTheme == AppThemePreference.system;

    return AppPageScaffold(
      title: l10n.navSettings,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(title: l10n.settingsAppearanceTitle),
                    GroupedInsetCard(
                      children: [
                        _IosThemeAppearanceCard(
                          title: l10n.settingsThemeTitle,
                          lightLabel: l10n.settingsThemeLight,
                          darkLabel: l10n.settingsThemeDark,
                          selectedIsDark: effectiveIsDark,
                          onSelectLight: () {
                            ref
                                .read(themeControllerProvider.notifier)
                                .selectTheme(AppThemePreference.light);
                          },
                          onSelectDark: () {
                            ref
                                .read(themeControllerProvider.notifier)
                                .selectTheme(AppThemePreference.dark);
                          },
                        ),
                        _SwitchSettingsRow(
                          icon: Icons.brightness_auto_outlined,
                          iconBg: colors.secondaryContainer,
                          iconFg: colors.onSecondaryContainer,
                          title: l10n.settingsThemeAutomatic,
                          value: isAutomatic,
                          activeTrackColor: semantic.positive,
                          onChanged: (enabled) {
                            ref
                                .read(themeControllerProvider.notifier)
                                .selectTheme(
                                  enabled
                                      ? AppThemePreference.system
                                      : (platformDark
                                          ? AppThemePreference.dark
                                          : AppThemePreference.light),
                                );
                          },
                        ),
                        _TextSizeSettingsRow(
                          title: l10n.settingsTextSizeTitle,
                          selected: currentTextScale,
                          labels: {
                            AppTextScalePreference.small:
                                l10n.settingsTextSizeSmall,
                            AppTextScalePreference.medium:
                                l10n.settingsTextSizeMedium,
                            AppTextScalePreference.large:
                                l10n.settingsTextSizeLarge,
                            AppTextScalePreference.extraLarge:
                                l10n.settingsTextSizeExtraLarge,
                          },
                          onSelected: (preference) {
                            ref
                                .read(textScaleControllerProvider.notifier)
                                .selectTextScale(preference);
                          },
                        ),
                        _SwitchSettingsRow(
                          icon: Icons.blur_on_outlined,
                          iconBg: colors.surfaceContainer,
                          iconFg: colors.onSurface,
                          title: l10n.settingsGlassTitle,
                          subtitle: l10n.settingsGlassSubtitle,
                          value: glassEnabled,
                          onChanged: (value) {
                            ref
                                .read(glassControllerProvider.notifier)
                                .setEnabled(value);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space24),
                    SectionHeader(title: l10n.settingsAboutTitle),
                    GroupedInsetCard(
                      children: [
                        _InfoRow(
                          icon: Icons.menu_book_outlined,
                          iconBg: colors.surfaceContainer,
                          iconFg: colors.onSurface,
                          label: l10n.appTitle,
                        ),
                        _InfoRow(
                          label: l10n.settingsVersionLabel,
                          trailingValue: appVersion,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LeadingIconBadge extends StatelessWidget {
  const _LeadingIconBadge({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
      ),
      child: Icon(icon, size: 22, color: foregroundColor),
    );
  }
}

/// iOS Display & Brightness-style Light/Dark preview selector.
class _IosThemeAppearanceCard extends StatelessWidget {
  const _IosThemeAppearanceCard({
    required this.title,
    required this.lightLabel,
    required this.darkLabel,
    required this.selectedIsDark,
    required this.onSelectLight,
    required this.onSelectDark,
  });

  final String title;
  final String lightLabel;
  final String darkLabel;
  final bool selectedIsDark;
  final VoidCallback onSelectLight;
  final VoidCallback onSelectDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LeadingIconBadge(
                icon: Icons.palette_outlined,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ThemePreviewOption(
                    label: lightLabel,
                    isDarkPreview: false,
                    selected: !selectedIsDark,
                    onTap: onSelectLight,
                  ),
                ),
                const SizedBox(width: AppTokens.space16),
                Expanded(
                  child: _ThemePreviewOption(
                    label: darkLabel,
                    isDarkPreview: true,
                    selected: selectedIsDark,
                    onTap: onSelectDark,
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

class _ThemePreviewOption extends StatelessWidget {
  const _ThemePreviewOption({
    required this.label,
    required this.isDarkPreview,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool isDarkPreview;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final frameBg = isDarkPreview
        ? AppTokens.darkBackground
        : AppTokens.lightSurfaceContainer;
    final miniBorder =
        isDarkPreview ? AppTokens.darkCardBorder : AppTokens.lightCardBorder;
    final miniAccent = AppTokens.brandPrimary;
    final miniContainer = isDarkPreview
        ? AppTokens.darkPrimaryContainer
        : AppTokens.lightPrimaryContainer;
    final miniMuted = isDarkPreview
        ? AppTokens.darkTextSecondary.withValues(alpha: 0.45)
        : AppTokens.lightTextSecondary.withValues(alpha: 0.35);

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Miniature phone card illustration matching Light vs Dark mode
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                height: 100,
                width: 76,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: frameBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  border: Border.all(
                    color: selected ? colors.secondary : miniBorder,
                    width: selected ? 2.5 : 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status / title bar mockup
                    Container(
                      height: 8,
                      width: 34,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 6,
                        width: 28,
                        decoration: BoxDecoration(
                          color: miniMuted,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusPill),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Inner mini card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: miniContainer,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusDefault),
                          border: Border.all(color: miniBorder, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 6,
                              width: 36,
                              decoration: BoxDecoration(
                                color: miniMuted,
                                borderRadius:
                                    BorderRadius.circular(AppTokens.radiusPill),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              height: 6,
                              width: 24,
                              decoration: BoxDecoration(
                                color: miniMuted,
                                borderRadius:
                                    BorderRadius.circular(AppTokens.radiusPill),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              height: 12,
                              decoration: BoxDecoration(
                                color: miniAccent,
                                borderRadius:
                                    BorderRadius.circular(AppTokens.radiusPill),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? colors.primary : colors.onSurface,
                ),
              ),
              const SizedBox(height: AppTokens.space4 + 2),
              Icon(
                selected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 24,
                color: selected ? colors.primary : colors.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextSizeSettingsRow extends StatelessWidget {
  const _TextSizeSettingsRow({
    required this.title,
    required this.selected,
    required this.labels,
    required this.onSelected,
  });

  final String title;
  final AppTextScalePreference selected;
  final Map<AppTextScalePreference, String> labels;
  final ValueChanged<AppTextScalePreference> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LeadingIconBadge(
                icon: Icons.text_fields_rounded,
                backgroundColor: colors.secondaryContainer,
                foregroundColor: colors.onSecondaryContainer,
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Wrap(
            spacing: AppTokens.space8,
            runSpacing: AppTokens.space8,
            children: [
              for (final option in AppTextScalePreference.values)
                _TextSizeChip(
                  label: labels[option] ?? option.storageKey,
                  selected: option == selected,
                  onTap: () => onSelected(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TextSizeChip extends StatelessWidget {
  const _TextSizeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bg = selected
        ? (isDark
            ? colors.primaryContainer
            : colors.primary.withValues(alpha: 0.14))
        : colors.surfaceContainerHigh;
    final border = selected
        ? (isDark ? colors.secondary : colors.primary)
        : colors.outlineVariant;
    final fg = selected
        ? (isDark ? colors.onPrimaryContainer : colors.primary)
        : colors.onSurface;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: bg,
        shape: StadiumBorder(
          side: BorderSide(color: border, width: selected ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space8,
              ),
              child: Center(
                widthFactor: 1.0,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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

class _SwitchSettingsRow extends StatelessWidget {
  const _SwitchSettingsRow({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.activeTrackColor,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeTrackColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => onChanged(!value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: AppTokens.space12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _LeadingIconBadge(
                icon: icon,
                backgroundColor: iconBg,
                foregroundColor: iconFg,
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Switch(
                value: value,
                activeTrackColor: activeTrackColor,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    this.trailingValue,
    this.icon,
    this.iconBg,
    this.iconFg,
  });

  final String label;
  final String? trailingValue;
  final IconData? icon;
  final Color? iconBg;
  final Color? iconFg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        child: Row(
          children: [
            if (icon != null && iconBg != null && iconFg != null) ...[
              _LeadingIconBadge(
                icon: icon!,
                backgroundColor: iconBg!,
                foregroundColor: iconFg!,
              ),
              const SizedBox(width: AppTokens.space16),
            ],
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (trailingValue != null) ...[
              const SizedBox(width: AppTokens.space12),
              Text(
                trailingValue!,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
