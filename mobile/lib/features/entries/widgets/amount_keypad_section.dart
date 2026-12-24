import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/ui/segmented_tab_bar.dart';
import '../../../core/ui/tactile_press.dart';
import '../../../data/app_database.dart';
import '../add_entry_controller.dart';

const List<int> _quickShagunAmounts = [
  101,
  501,
  1101,
  2101,
  5001,
  11001,
];

/// Cash/Gift toggle, large amount display, quick shagun chips, and in-app
/// number pad (never opening the system keyboard for cash amounts).
class AmountKeypadSection extends ConsumerStatefulWidget {
  const AmountKeypadSection({
    super.key,
    required this.entryArgs,
  });

  final AddEntryArgs entryArgs;

  @override
  ConsumerState<AmountKeypadSection> createState() =>
      _AmountKeypadSectionState();
}

class _AmountKeypadSectionState extends ConsumerState<AmountKeypadSection> {
  final TextEditingController _giftController = TextEditingController();

  @override
  void dispose() {
    _giftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = addEntryControllerProvider(widget.entryArgs);
    final kind = ref.watch(provider.select((s) => s.kind));
    final notifier = ref.read(provider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedTabBar<EntryKind>(
          selectedValue: kind,
          onChanged: notifier.setKind,
          options: [
            SegmentedTabOption(
              value: EntryKind.cash,
              label: l10n.addEntryKindCash,
              icon: Icons.payments_outlined,
            ),
            SegmentedTabOption(
              value: EntryKind.gift,
              label: l10n.addEntryKindGift,
              icon: Icons.card_giftcard_outlined,
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        if (kind == EntryKind.cash)
          _CashEntryBody(entryArgs: widget.entryArgs)
        else
          _GiftEntryField(
            entryArgs: widget.entryArgs,
            controller: _giftController,
          ),
      ],
    );
  }
}

class _CashEntryBody extends ConsumerWidget {
  const _CashEntryBody({required this.entryArgs});

  final AddEntryArgs entryArgs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = addEntryControllerProvider(entryArgs);
    final amountDigits = ref.watch(provider.select((s) => s.amountDigits));
    final amount = int.tryParse(amountDigits) ?? 0;
    final notifier = ref.read(provider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space16),
            child: Column(
              children: [
                Text(
                  l10n.addEntryAmountLabel,
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  formatRupees(l10n.localeName, amount),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: amount > 0
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Wrap(
          spacing: AppTokens.space8,
          runSpacing: AppTokens.space8,
          children: [
            for (final chipAmount in _quickShagunAmounts)
              _QuickAmountChip(
                label: formatRupees(l10n.localeName, chipAmount),
                selected: amount == chipAmount,
                onTap: () {
                  HapticFeedback.selectionClick();
                  notifier.setQuickAmount(chipAmount);
                },
              ),
          ],
        ),
        const SizedBox(height: AppTokens.space12),
        _InAppNumberPad(
          onDigit: (d) {
            HapticFeedback.selectionClick();
            notifier.appendDigit(d);
          },
          onBackspace: () {
            HapticFeedback.selectionClick();
            notifier.backspaceDigit();
          },
          onClear: () {
            HapticFeedback.mediumImpact();
            notifier.clearAmount();
          },
          backspaceTooltip: l10n.addEntryBackspaceTooltip,
        ),
      ],
    );
  }
}

class _GiftEntryField extends ConsumerWidget {
  const _GiftEntryField({
    required this.entryArgs,
    required this.controller,
  });

  final AddEntryArgs entryArgs;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = addEntryControllerProvider(entryArgs);
    final giftNote = ref.watch(provider.select((s) => s.giftNote));
    final notifier = ref.read(provider.notifier);

    if (controller.text != giftNote) {
      controller.value = TextEditingValue(
        text: giftNote,
        selection: TextSelection.collapsed(offset: giftNote.length),
      );
    }

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.next,
      onChanged: notifier.setGiftNote,
      decoration: InputDecoration(
        labelText: l10n.addEntryGiftLabel,
        hintText: l10n.addEntryGiftHint,
      ),
    );
  }
}

class _QuickAmountChip extends StatefulWidget {
  const _QuickAmountChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_QuickAmountChip> createState() => _QuickAmountChipState();
}

class _QuickAmountChipState extends State<_QuickAmountChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppTokens.radiusPill);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: TactilePressEffect(
        pressed: _pressed,
        borderRadius: radius,
        child: Material(
          color: widget.selected ? colors.primary : colors.surfaceContainer,
          shape: StadiumBorder(
            side: BorderSide(
              color: widget.selected ? colors.primary : colors.outline,
              width: widget.selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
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
                    widget.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: widget.selected
                          ? colors.onPrimary
                          : colors.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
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

class _InAppNumberPad extends StatelessWidget {
  const _InAppNumberPad({
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.backspaceTooltip,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final String backspaceTooltip;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              for (var i = 0; i < row.length; i++) ...[
                if (i > 0) const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: _KeypadDigitKey(
                    label: row[i],
                    onTap: () => onDigit(row[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppTokens.space8),
        ],
        Row(
          children: [
            Expanded(
              child: _KeypadDigitKey(
                label: '00',
                onTap: () => onDigit('00'),
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: _KeypadDigitKey(
                label: '0',
                onTap: () => onDigit('0'),
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: _KeypadBackspaceKey(
                tooltip: backspaceTooltip,
                onTap: onBackspace,
                onLongPress: onClear,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeypadDigitKey extends StatefulWidget {
  const _KeypadDigitKey({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  State<_KeypadDigitKey> createState() => _KeypadDigitKeyState();
}

class _KeypadDigitKeyState extends State<_KeypadDigitKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppTokens.radiusButton);

    return TactilePressEffect(
      pressed: _pressed,
      borderRadius: radius,
      child: Material(
        color: colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Center(
              child: Text(
                widget.label,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeypadBackspaceKey extends StatefulWidget {
  const _KeypadBackspaceKey({
    required this.tooltip,
    required this.onTap,
    required this.onLongPress,
  });

  final String tooltip;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<_KeypadBackspaceKey> createState() => _KeypadBackspaceKeyState();
}

class _KeypadBackspaceKeyState extends State<_KeypadBackspaceKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTokens.radiusButton);

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        excludeFromSemantics: true,
        child: TactilePressEffect(
          pressed: _pressed,
          borderRadius: radius,
          child: Material(
            color: colors.surfaceContainerHigh,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: colors.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onHighlightChanged: (v) => setState(() => _pressed = v),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Center(
                  child: Icon(
                    Icons.backspace_outlined,
                    size: 24,
                    color: colors.onSurface,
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
