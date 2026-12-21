import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/providers.dart';

/// Persistence interface for the opening splash animation toggle and launch
/// counter.
abstract interface class SplashPreferenceStore {
  Future<bool?> readOpeningAnimationEnabled();

  Future<void> writeOpeningAnimationEnabled(bool enabled);

  Future<int> readLaunchCount();

  Future<void> writeLaunchCount(int count);
}

/// Device persistence backed by [SharedPreferencesAsync].
class SharedPreferencesSplashStore implements SplashPreferenceStore {
  SharedPreferencesSplashStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const String _openingAnimKey = 'opening_animation_enabled';
  static const String _launchCountKey = 'cold_launch_count';

  final SharedPreferencesAsync _prefs;

  @override
  Future<bool?> readOpeningAnimationEnabled() =>
      _prefs.getBool(_openingAnimKey);

  @override
  Future<void> writeOpeningAnimationEnabled(bool enabled) =>
      _prefs.setBool(_openingAnimKey, enabled);

  @override
  Future<int> readLaunchCount() async =>
      await _prefs.getInt(_launchCountKey) ?? 0;

  @override
  Future<void> writeLaunchCount(int count) =>
      _prefs.setInt(_launchCountKey, count);
}

/// Provides [SplashPreferenceStore]. Overridden in tests.
final splashPreferenceStoreProvider = Provider<SplashPreferenceStore>((ref) {
  return SharedPreferencesSplashStore();
});

/// Manages the user's "Opening animation" setting (defaults to `true`).
final openingAnimationControllerProvider =
    AsyncNotifierProvider<OpeningAnimationController, bool>(
  OpeningAnimationController.new,
);

/// Effective flag indicating whether the opening book animation is enabled.
final openingAnimationEnabledProvider = Provider<bool>((ref) {
  return ref.watch(openingAnimationControllerProvider).value ?? true;
});

/// Riverpod 3.5 [AsyncNotifier] persisting the "Opening animation" toggle.
class OpeningAnimationController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final store = ref.watch(splashPreferenceStoreProvider);
    return await store.readOpeningAnimationEnabled() ?? true;
  }

  /// Saves [enabled] on the device and updates UI listeners.
  Future<void> setEnabled(bool enabled) async {
    final store = ref.read(splashPreferenceStoreProvider);
    await store.writeOpeningAnimationEnabled(enabled);
    if (!ref.mounted) return;
    state = AsyncData(enabled);
  }
}

/// Reads the persisted cold-start launch count (0 on first launch).
final splashLaunchCountProvider = FutureProvider<int>((ref) async {
  final store = ref.watch(splashPreferenceStoreProvider);
  return store.readLaunchCount();
});

/// Warms up the local Drift SQLite database in parallel with the splash.
final appDatabaseWarmupProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  await db.customSelect('SELECT 1').get();
});

/// Tracks cold-start splash completion for this app process so the splash plays
/// only on cold start and never on background resume.
final splashSessionProvider =
    NotifierProvider<SplashSessionController, bool>(
  SplashSessionController.new,
);

/// Riverpod 3.5 [Notifier] gating the one-time cold-start splash route.
class SplashSessionController extends Notifier<bool> {
  bool _launchRecorded = false;

  @override
  bool build() => false;

  /// Records a cold launch once per process and increments the counter.
  Future<void> recordColdLaunch() async {
    if (_launchRecorded) return;
    _launchRecorded = true;
    final store = ref.read(splashPreferenceStoreProvider);
    final current = await store.readLaunchCount();
    await store.writeLaunchCount(current + 1);
  }

  /// Marks the cold-start splash finished so [GoRouter] can enter the app.
  void completeSplash() {
    if (!state) {
      state = true;
    }
  }
}
