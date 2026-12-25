import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Result returned when asking the user to pick a contact from the device
/// Contacts application.
sealed class DeviceContactPickOutcome {
  const DeviceContactPickOutcome();
}

/// User selected a contact with normalized phone numbers (if any).
final class DeviceContactPicked extends DeviceContactPickOutcome {
  const DeviceContactPicked({
    this.displayName,
    this.phoneNumbers = const [],
  });

  final String? displayName;
  final List<String> phoneNumbers;
}

/// User dismissed the system contacts picker without selecting anyone.
final class DeviceContactCancelled extends DeviceContactPickOutcome {
  const DeviceContactCancelled();
}

/// Contacts permission was denied when the user tapped "Pick from contacts".
final class DeviceContactPermissionDenied extends DeviceContactPickOutcome {
  const DeviceContactPermissionDenied({required this.permanentlyDenied});

  final bool permanentlyDenied;
}

/// Launches the OS Contacts picker after checking/requesting read permission
/// on demand (never at app startup). Overridable in widget tests.
abstract interface class DeviceContactPicker {
  Future<DeviceContactPickOutcome> pickContact();

  Future<void> openAppSettings();
}

/// Production implementation backed by `flutter_contacts` (`2.6.x`).
class FlutterContactsDevicePicker implements DeviceContactPicker {
  const FlutterContactsDevicePicker();

  @override
  Future<DeviceContactPickOutcome> pickContact() async {
    final status =
        await FlutterContacts.permissions.request(PermissionType.read);

    final allowed = status == PermissionStatus.granted ||
        status == PermissionStatus.limited;
    if (!allowed) {
      return DeviceContactPermissionDenied(
        permanentlyDenied: status == PermissionStatus.permanentlyDenied ||
            status == PermissionStatus.restricted,
      );
    }

    final picked = await FlutterContacts.native.showPicker(
      properties: const {ContactProperty.name, ContactProperty.phone},
    );
    if (picked == null) {
      return const DeviceContactCancelled();
    }

    final trimmedName = picked.displayName?.trim();
    final uniqueNumbers = <String>[];
    for (final phone in picked.phones) {
      final normalized = normalizePickedPhoneDigits(phone.number);
      if (normalized.isNotEmpty && !uniqueNumbers.contains(normalized)) {
        uniqueNumbers.add(normalized);
      }
    }

    return DeviceContactPicked(
      displayName:
          (trimmedName != null && trimmedName.isNotEmpty) ? trimmedName : null,
      phoneNumbers: uniqueNumbers,
    );
  }

  @override
  Future<void> openAppSettings() {
    return FlutterContacts.permissions.openSettings();
  }
}

/// Normalizes a formatted device contact phone number into dialable digits
/// compatible with Vevahar Book's digits-only phone field.
String normalizePickedPhoneDigits(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 12 && digits.startsWith('91')) {
    return digits.substring(2);
  }
  if (digits.length == 11 && digits.startsWith('0')) {
    return digits.substring(1);
  }
  return digits;
}

/// Provides [DeviceContactPicker]. Override in tests to avoid platform
/// channel calls.
final deviceContactPickerProvider = Provider<DeviceContactPicker>((ref) {
  return const FlutterContactsDevicePicker();
});
