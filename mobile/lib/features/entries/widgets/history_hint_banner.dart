import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../data/app_database.dart';
import '../add_entry_controller.dart';

/// Shows directional cash history for the selected person (return suggestion
/// with an action button on attended events, or informational note on hosted).
class HistoryHintBanner extends ConsumerWidget {
  const HistoryHintBanner({
    super.key,
    required this.entryArgs,
    required this.eventDirection,
  });

  final AddEntryArgs entryArgs;
  final EventDirection eventDirection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPerson = ref.watch(
      addEntryControllerProvider(entryArgs).select((s) => s.selectedPerson),
    );
    if (selectedPerson == null) {
      return const SizedBox.shrink();
    }

    final hintAsync = ref.watch(
      entryHistoryHintProvider(
        (personId: selectedPerson.id, eventDirection: eventDirection),
      ),
    );
    final hint = hintAsync.value;
    if (hint == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final l10n = context.l10n;
    final formattedAmount = formatRupees(l10n.localeName, hint.amount);
    final yearText = hint.eventDate.year.toString();

    final isAttended = eventDirection == EventDirection.attended;
    final containerColor =
        isAttended ? semantic.warningContainer : colors.primaryContainer;
    final iconColor =
        isAttended ? semantic.onWarningContainer : colors.onPrimaryContainer;
    final iconData = isAttended ? Icons.lightbulb_outline : Icons.history;

    final message = isAttended
        ? l10n.addEntryReturnHintMessage(
            selectedPerson.name,
            formattedAmount,
            hint.eventTitle,
            yearText,
          )
        : l10n.addEntryGivenHintMessage(
            selectedPerson.name,
            formattedAmount,
            hint.eventTitle,
            yearText,
          );

    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(iconData, size: 24, color: iconColor),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (isAttended) ...[
            const SizedBox(height: AppTokens.space12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: () {
                  ref
                      .read(addEntryControllerProvider(entryArgs).notifier)
                      .setQuickAmount(hint.amount);
                },
                child: Text(l10n.addEntryReturnHintUseButton(formattedAmount)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
