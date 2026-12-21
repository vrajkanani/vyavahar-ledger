import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../l10n/locale_controller.dart';
import '../theme/app_tokens.dart';

/// Top-right rounded pill language selector button with a popup menu for
/// Gujarati, Hindi, and English.
class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  String _shortCode(String code) {
    return switch (code) {
      'gu' => 'ગુજ',
      'hi' => 'हिं',
      _ => 'EN',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currentCode =
        ref.watch(localeControllerProvider).value?.locale.languageCode ??
            defaultAppLocale.languageCode;

    final options = [
      (code: 'gu', label: l10n.languageGujarati),
      (code: 'hi', label: l10n.languageHindi),
      (code: 'en', label: l10n.languageEnglish),
    ];

    return PopupMenuButton<String>(
      tooltip: l10n.changeLanguageTooltip,
      initialValue: currentCode,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        side: BorderSide(color: colors.outlineVariant),
      ),
      onSelected: (code) {
        ref.read(localeControllerProvider.notifier).selectLanguage(code);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space8,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          border: Border.all(color: colors.outlineVariant, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate, size: 20, color: colors.secondary),
            const SizedBox(width: AppTokens.space4 + 2),
            Text(
              _shortCode(currentCode),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (menuContext) {
        return [
          for (final option in options)
            PopupMenuItem<String>(
              value: option.code,
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      option.label,
                      style: Theme.of(menuContext).textTheme.bodyLarge?.copyWith(
                            fontWeight: currentCode == option.code
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: currentCode == option.code
                                ? colors.secondary
                                : colors.onSurface,
                          ),
                    ),
                  ),
                  if (currentCode == option.code) ...[
                    const SizedBox(width: AppTokens.space12),
                    Icon(Icons.check, size: 20, color: colors.secondary),
                  ],
                ],
              ),
            ),
        ];
      },
    );
  }
}
