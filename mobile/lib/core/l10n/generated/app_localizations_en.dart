// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vevahar Book – Shagun & Chandlo Diary';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languagePickerSubtitle =>
      'You can change this anytime in Settings.';

  @override
  String get languageGujarati => 'ગુજરાતી';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageEnglish => 'English';

  @override
  String get navFunctions => 'Functions';

  @override
  String get navPeople => 'People';

  @override
  String get navSettings => 'Settings';

  @override
  String get functionsEmptyTitle => 'No functions yet';

  @override
  String get functionsEmptyMessage =>
      'Weddings and family functions you add will appear here.';

  @override
  String get peopleEmptyTitle => 'No people added yet';

  @override
  String get peopleEmptyMessage =>
      'Relatives, friends, and guests you record will appear here.';

  @override
  String get settingsLanguageTitle => 'App Language';

  @override
  String get settingsLanguageSubtitle =>
      'Choose the language for buttons and labels.';

  @override
  String get settingsSelectedBadge => 'Selected';

  @override
  String get commonLoading => 'Loading...';
}
