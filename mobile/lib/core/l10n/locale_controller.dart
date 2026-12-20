import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Default language on first launch before the user picks one.
const Locale defaultAppLocale = Locale('gu');

/// Language codes supported by the app.
const List<String> supportedLanguageCodes = ['gu', 'hi', 'en'];

/// State representing the active locale and whether the user has completed the
/// initial language selection.
class LocaleSelectionState {
  const LocaleSelectionState({
    required this.locale,
    required this.hasChosenLanguage,
  });

  final Locale locale;
  final bool hasChosenLanguage;
}

/// Persistence interface for the user's selected app language.
abstract interface class LocalePreferenceStore {
  Future<String?> readLanguageCode();

  Future<void> writeLanguageCode(String languageCode);
}

/// Device persistence backed by [SharedPreferencesAsync].
class SharedPreferencesLocaleStore implements LocalePreferenceStore {
  SharedPreferencesLocaleStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const String _languageKey = 'app_language_code';
  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> readLanguageCode() => _prefs.getString(_languageKey);

  @override
  Future<void> writeLanguageCode(String languageCode) =>
      _prefs.setString(_languageKey, languageCode);
}

/// Provides [LocalePreferenceStore]. Overridden in widget tests.
final localePreferenceStoreProvider = Provider<LocalePreferenceStore>((ref) {
  return SharedPreferencesLocaleStore();
});

/// Manages the active [Locale] and persists user language choices.
final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, LocaleSelectionState>(
  LocaleController.new,
);

/// Riverpod 3.5 [AsyncNotifier] holding [LocaleSelectionState].
class LocaleController extends AsyncNotifier<LocaleSelectionState> {
  @override
  Future<LocaleSelectionState> build() async {
    final store = ref.watch(localePreferenceStoreProvider);
    final savedCode = await store.readLanguageCode();
    if (savedCode != null && supportedLanguageCodes.contains(savedCode)) {
      return LocaleSelectionState(
        locale: Locale(savedCode),
        hasChosenLanguage: true,
      );
    }
    return const LocaleSelectionState(
      locale: defaultAppLocale,
      hasChosenLanguage: false,
    );
  }

  /// Saves [languageCode] on the device and updates the active locale.
  Future<void> selectLanguage(String languageCode) async {
    if (!supportedLanguageCodes.contains(languageCode)) return;
    final store = ref.read(localePreferenceStoreProvider);
    await store.writeLanguageCode(languageCode);
    if (!ref.mounted) return;
    state = AsyncData(
      LocaleSelectionState(
        locale: Locale(languageCode),
        hasChosenLanguage: true,
      ),
    );
  }
}
