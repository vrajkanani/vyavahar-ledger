import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';

/// Shared stack of large (>= 56 dp) language selection buttons reused on the
/// first-launch picker and Settings screen.
class LanguageOptionButtons extends StatelessWidget {
  const LanguageOptionButtons({
    super.key,
    required this.onSelected,
    this.selectedLanguageCode,
  });

  final ValueChanged<String> onSelected;
  final String? selectedLanguageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      (code: 'gu', label: l10n.languageGujarati),
      (code: 'hi', label: l10n.languageHindi),
      (code: 'en', label: l10n.languageEnglish),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          _LanguageButton(
            label: options[i].label,
            isSelected: selectedLanguageCode == options[i].code,
            selectedBadgeText: l10n.settingsSelectedBadge,
            onPressed: () => onSelected(options[i].code),
          ),
        ],
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.isSelected,
    required this.selectedBadgeText,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final String selectedBadgeText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final content = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        Text(label),
        if (isSelected)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 22),
              const SizedBox(width: 6),
              Text(selectedBadgeText),
            ],
          ),
      ],
    );

    if (isSelected) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: content,
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: content,
        ),
      ),
    );
  }
}
