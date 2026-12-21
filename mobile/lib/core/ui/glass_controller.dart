import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistence interface for the user's glass-effect preference.
abstract interface class GlassPreferenceStore {
  Future<bool?> readGlassEnabled();

  Future<void> writeGlassEnabled(bool enabled);
}

/// Device persistence backed by [SharedPreferencesAsync].
class SharedPreferencesGlassStore implements GlassPreferenceStore {
  SharedPreferencesGlassStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const String _glassKey = 'glass_effect_enabled';
  final SharedPreferencesAsync _prefs;

  @override
  Future<bool?> readGlassEnabled() => _prefs.getBool(_glassKey);

  @override
  Future<void> writeGlassEnabled(bool enabled) =>
      _prefs.setBool(_glassKey, enabled);
}

/// Checks whether the device reports low-RAM constraints on Android.
abstract interface class LowRamDeviceChecker {
  Future<bool> isLowRamDevice();
}

/// Android implementation backed by `device_info_plus`.
class DeviceInfoLowRamChecker implements LowRamDeviceChecker {
  DeviceInfoLowRamChecker([DeviceInfoPlugin? plugin])
      : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  @override
  Future<bool> isLowRamDevice() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final androidInfo = await _plugin.androidInfo;
      return androidInfo.isLowRamDevice;
    } catch (_) {
      return false;
    }
  }
}

/// Provides [GlassPreferenceStore]. Overridden in tests.
final glassPreferenceStoreProvider = Provider<GlassPreferenceStore>((ref) {
  return SharedPreferencesGlassStore();
});

/// Provides [LowRamDeviceChecker]. Overridden in tests.
final lowRamDeviceCheckerProvider = Provider<LowRamDeviceChecker>((ref) {
  return DeviceInfoLowRamChecker();
});

/// Manages the glass effect setting, defaulting OFF on low-RAM Android devices
/// and ON elsewhere unless overridden by the user in Settings.
final glassControllerProvider =
    AsyncNotifierProvider<GlassController, bool>(
  GlassController.new,
);

/// Effective glass on/off flag read by [GlassSurface].
final glassEnabledProvider = Provider<bool>((ref) {
  return ref.watch(glassControllerProvider).value ?? false;
});

/// Riverpod 3.5 [AsyncNotifier] holding whether glass is enabled.
class GlassController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final store = ref.watch(glassPreferenceStoreProvider);
    final saved = await store.readGlassEnabled();
    if (saved != null) {
      return saved;
    }
    final checker = ref.watch(lowRamDeviceCheckerProvider);
    final isLowRam = await checker.isLowRamDevice();
    return !isLowRam;
  }

  /// Persists [enabled] and updates [glassEnabledProvider].
  Future<void> setEnabled(bool enabled) async {
    final store = ref.read(glassPreferenceStoreProvider);
    await store.writeGlassEnabled(enabled);
    if (!ref.mounted) return;
    state = AsyncData(enabled);
  }
}
