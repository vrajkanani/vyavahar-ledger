import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contacts/device_contact_picker.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/ui/app_top_banner.dart';

/// Shared handler that asks for Contacts permission on tap (never at app
/// launch), launches the OS Contacts picker, and fills [nameController] and
/// [phoneController].
Future<void> pickContactIntoPersonControllers({
  required BuildContext context,
  required WidgetRef ref,
  required TextEditingController nameController,
  required TextEditingController phoneController,
  required ValueChanged<String> onNameChanged,
  required ValueChanged<String> onPhoneChanged,
  bool preserveExistingName = false,
}) async {
  final l10n = context.l10n;
  final picker = ref.read(deviceContactPickerProvider);
  dismissAppTopBanner();

  try {
    final outcome = await picker.pickContact();
    if (!context.mounted) return;

    switch (outcome) {
      case DeviceContactCancelled():
        return;
      case DeviceContactPermissionDenied(:final permanentlyDenied):
        showAppTopBanner(
          context,
          message: l10n.personContactPermissionDenied,
          tone: AppBannerTone.warning,
          duration: const Duration(seconds: 5),
          actionLabel:
              permanentlyDenied ? l10n.personContactOpenSettingsButton : null,
          onAction: permanentlyDenied ? picker.openAppSettings : null,
        );
      case DeviceContactPicked(:final displayName, :final phoneNumbers):
        final shouldFillName = displayName != null &&
            (!preserveExistingName || nameController.text.trim().isEmpty);
        if (shouldFillName) {
          nameController.text = displayName;
          onNameChanged(displayName);
        }

        if (phoneNumbers.isEmpty) {
          showAppTopBanner(
            context,
            message: l10n.personContactNoPhoneError,
            tone: AppBannerTone.info,
          );
          return;
        }

        final String? chosenNumber;
        if (phoneNumbers.length == 1) {
          chosenNumber = phoneNumbers.single;
        } else {
          chosenNumber = await _showPhoneNumberChoiceSheet(
            context,
            numbers: phoneNumbers,
          );
        }
        if (chosenNumber == null || !context.mounted) return;

        phoneController.text = chosenNumber;
        onPhoneChanged(chosenNumber);
    }
  } on PlatformException {
    if (context.mounted) {
      showAppTopBanner(
        context,
        message: l10n.personContactPickerError,
        tone: AppBannerTone.error,
      );
    }
  }
}

Future<String?> _showPhoneNumberChoiceSheet(
  BuildContext context, {
  required List<String> numbers,
}) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  final colors = theme.colorScheme;

  return showModalBottomSheet<String>(
    context: context,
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
                l10n.personContactChooseNumberTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppTokens.space16),
              for (var i = 0; i < numbers.length; i++) ...[
                if (i > 0) const SizedBox(height: AppTokens.space8),
                Material(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(sheetContext).pop(numbers[i]),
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
                              Icons.phone_outlined,
                              color: colors.secondary,
                              size: 22,
                            ),
                            const SizedBox(width: AppTokens.space12),
                            Expanded(
                              child: Text(
                                numbers[i],
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
