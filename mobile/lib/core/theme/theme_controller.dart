import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-selectable app theme preference (defaults to [AppThemePreference.dark]).
enum AppThemePreference {
  light('light', ThemeMode.light),
  dark('dark', ThemeMode.dark),
  system('system', ThemeMode.system);

  const AppThemePreference(this.storageKey, this.themeMode);

  final String storageKey;
  final ThemeMode themeMode;

  static AppThemePreference fromStorageKey(String? key) {
    return switch (key) {
      'light' => AppThemePreference.light,
      'system' => AppThemePreference.system,
      _ => AppThemePreference.dark,
    };
  }
}

/// Persistence interface for the user's selected theme mode.
abstract interface class ThemePreferenceStore {
  Future<String?> readThemeKey();

  Future<void> writeThemeKey(String key);
}

/// Device persistence backed by [SharedPreferencesAsync].
class SharedPreferencesThemeStore implements ThemePreferenceStore {
  SharedPreferencesThemeStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const String _themeKey = 'app_theme_mode';
  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> readThemeKey() => _prefs.getString(_themeKey);

  @override
  Future<void> writeThemeKey(String key) => _prefs.setString(_themeKey, key);
}

/// Provides [ThemePreferenceStore]. Overridden in tests.
final themePreferenceStoreProvider = Provider<ThemePreferenceStore>((ref) {
  return SharedPreferencesThemeStore();
});

/// Manages the selected [AppThemePreference] (defaulting to Dark).
final themeControllerProvider =
    AsyncNotifierProvider<ThemeController, AppThemePreference>(
  ThemeController.new,
);

/// Effective [ThemeMode] consumed by [MaterialApp.router].
final themeModeProvider = Provider<ThemeMode>((ref) {
  return (ref.watch(themeControllerProvider).value ??
          AppThemePreference.dark)
      .themeMode;
});

/// Riverpod 3.5 [AsyncNotifier] persisting theme choices.
class ThemeController extends AsyncNotifier<AppThemePreference> {
  @override
  Future<AppThemePreference> build() async {
    final store = ref.watch(themePreferenceStoreProvider);
    final savedKey = await store.readThemeKey();
    return AppThemePreference.fromStorageKey(savedKey);
  }

  /// Saves [preference] on the device and updates [themeModeProvider].
  Future<void> selectTheme(AppThemePreference preference) async {
    final store = ref.read(themePreferenceStoreProvider);
    await store.writeThemeKey(preference.storageKey);
    if (!ref.mounted) return;
    state = AsyncData(preference);
  }
}
