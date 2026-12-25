import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../data/app_database.dart';

/// Shows a solid bottom sheet listing potential duplicate [Person] matches.
///
/// Returns `(addNew: false, person: match)` when the user selects an existing
/// match, `(addNew: true, person: null)` when the user chooses to add as new,
/// or `null` if dismissed.
Future<({bool addNew, Person? person})?> showDuplicatePersonSheet(
  BuildContext context, {
  required List<Person> matches,
}) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  final colors = theme.colorScheme;

  return showModalBottomSheet<({bool addNew, Person? person})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTokens.radiusCard),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space16,
            AppTokens.space24,
            AppTokens.space16,
            AppTokens.space24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.addEntryDuplicateTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppTokens.space4),
              Text(
                l10n.addEntryDuplicateSubtitle,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppTokens.space16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: matches.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppTokens.space8),
                  itemBuilder: (itemContext, index) {
                    final match = matches[index];
                    final details = [
                      if (match.village != null) match.village!,
                      if (match.phone != null) match.phone!,
                    ].join(' · ');

                    return Container(
                      padding: const EdgeInsets.all(AppTokens.space12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHigh,
                        borderRadius:
                            BorderRadius.circular(AppTokens.radiusCard),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            match.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          if (details.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.space4),
                            Text(
                              details,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: AppTokens.space12),
                          OutlinedButton(
                            onPressed: () => Navigator.of(sheetContext).pop(
                              (addNew: false, person: match),
                            ),
                            child: Text(l10n.addEntryDuplicateSamePersonButton),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(
                  (addNew: true, person: null),
                ),
                child: Text(l10n.addEntryDuplicateAddNewButton),
              ),
            ],
          ),
        ),
      );
    },
  );
}
