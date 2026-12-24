import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-selectable in-app text scale multiplier (defaults to [medium]).
enum AppTextScalePreference {
  small('small', 0.9),
  medium('medium', 1.0),
  large('large', 1.15),
  extraLarge('extra_large', 1.3);

  const AppTextScalePreference(this.storageKey, this.multiplier);

  final String storageKey;
  final double multiplier;

  /// Multiplies the OS/system text scale by [multiplier] and clamps to `<= 2.0`.
  double computeEffectiveScale(double systemScale) {
    return math.min(2.0, math.max(0.5, systemScale * multiplier));
  }

  /// Resolves a stored key string, defaulting to [medium].
  static AppTextScalePreference fromStorageKey(String? key) {
    return switch (key) {
      'small' => AppTextScalePreference.small,
      'large' => AppTextScalePreference.large,
      'extra_large' => AppTextScalePreference.extraLarge,
      _ => AppTextScalePreference.medium,
    };
  }
}

/// Persistence interface for the user's selected in-app text size.
abstract interface class TextScalePreferenceStore {
  Future<String?> readTextScaleKey();

  Future<void> writeTextScaleKey(String key);
}

/// Device persistence backed by [SharedPreferencesAsync].
class SharedPreferencesTextScaleStore implements TextScalePreferenceStore {
  SharedPreferencesTextScaleStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const String _textScaleKey = 'app_text_scale_mode';
  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> readTextScaleKey() => _prefs.getString(_textScaleKey);

  @override
  Future<void> writeTextScaleKey(String key) =>
      _prefs.setString(_textScaleKey, key);
}

/// Provides [TextScalePreferenceStore]. Overridden in widget tests.
final textScalePreferenceStoreProvider =
    Provider<TextScalePreferenceStore>((ref) {
  return SharedPreferencesTextScaleStore();
});

/// Manages the selected [AppTextScalePreference] (defaulting to Medium `1.0x`).
final textScaleControllerProvider =
    AsyncNotifierProvider<TextScaleController, AppTextScalePreference>(
  TextScaleController.new,
);

/// Effective text scale multiplier applied on top of system `MediaQuery`.
final textScaleMultiplierProvider = Provider<double>((ref) {
  return (ref.watch(textScaleControllerProvider).value ??
          AppTextScalePreference.medium)
      .multiplier;
});

/// Riverpod 3.5 [AsyncNotifier] persisting in-app text size choices.
class TextScaleController extends AsyncNotifier<AppTextScalePreference> {
  @override
  Future<AppTextScalePreference> build() async {
    final store = ref.watch(textScalePreferenceStoreProvider);
    final savedKey = await store.readTextScaleKey();
    return AppTextScalePreference.fromStorageKey(savedKey);
  }

  /// Saves [preference] on the device and updates listeners.
  Future<void> selectTextScale(AppTextScalePreference preference) async {
    final store = ref.read(textScalePreferenceStoreProvider);
    await store.writeTextScaleKey(preference.storageKey);
    if (!ref.mounted) return;
    state = AsyncData(preference);
  }
}
