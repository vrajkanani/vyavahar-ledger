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
  String get settingsGlassTitle => 'Glass effect';

  @override
  String get settingsGlassSubtitle =>
      'Soft frosted look for header and bottom bar. Turn off for faster speed on older phones.';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeAutomatic => 'Automatic';

  @override
  String get splashAppName => 'Vevahar Book';

  @override
  String get splashTagline => 'Shagun & Chandlo Diary';

  @override
  String get settingsOpeningAnimationTitle => 'Opening animation';

  @override
  String get settingsOpeningAnimationSubtitle =>
      'Play book-opening animation on launch';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get changeLanguageTooltip => 'Change language';

  @override
  String get datePickerToday => 'Today';

  @override
  String get datePickerYesterday => 'Yesterday';

  @override
  String get datePickerTomorrow => 'Tomorrow';

  @override
  String get datePickerSelect => 'Select';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonGenericError => 'Something went wrong. Please try again.';

  @override
  String get functionsUpcomingSection => 'Upcoming';

  @override
  String get functionsPastSection => 'Past';

  @override
  String get functionsCreateButton => 'Create function';

  @override
  String get functionDirectionHostedShort => 'At my home';

  @override
  String get functionDirectionAttendedShort => 'Attended';

  @override
  String functionEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: '0 entries',
    );
    return '$_temp0';
  }

  @override
  String functionGiftCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gifts',
      one: '1 gift',
      zero: '0 gifts',
    );
    return '$_temp0';
  }

  @override
  String get functionTotalCashReceived => 'Cash received';

  @override
  String get functionTotalCash => 'Total cash';

  @override
  String get eventTypeWedding => 'Wedding';

  @override
  String get eventTypeEngagement => 'Engagement';

  @override
  String get eventTypeHousewarming => 'Housewarming';

  @override
  String get eventTypeBabyShower => 'Baby shower';

  @override
  String get eventTypeMemorial => 'Memorial';

  @override
  String get eventTypeOther => 'Other';

  @override
  String get eventFormCreateTitle => 'Create function';

  @override
  String get eventFormEditTitle => 'Edit function';

  @override
  String get eventFormTypeLabel => 'Type of function';

  @override
  String get eventFormDirectionLabel => 'Where was the function?';

  @override
  String get eventDirectionHostedOption => 'Function at my home';

  @override
  String get eventDirectionAttendedOption => 'I attended a function';

  @override
  String get eventFormTitleLabel => 'Function name';

  @override
  String get eventFormTitleHint => 'e.g. Rameshbhai\'s Wedding';

  @override
  String get eventFormDateLabel => 'Date';

  @override
  String get eventFormPlaceLabel => 'Place (optional)';

  @override
  String get eventFormPlaceHint => 'e.g. Rajkot or Wadi name';

  @override
  String get eventFormSaveButton => 'Save';

  @override
  String get eventFormTitleRequiredError => 'Please enter a function name.';

  @override
  String get eventFormDirectionChangeBlockedError =>
      'Cannot switch between home and attended after entries are added.';

  @override
  String get eventDetailSummaryTitle => 'Summary';

  @override
  String get eventDetailEntriesHeading => 'Entries';

  @override
  String get eventDetailNoEntries =>
      'No entries recorded for this function yet.';

  @override
  String get eventDetailAddEntryButton => 'Add entry';

  @override
  String get eventDetailAddEntryComingSoon =>
      'Add entry screen is coming soon.';

  @override
  String get eventDetailNotFound => 'This function could not be found.';

  @override
  String get eventDetailEditTooltip => 'Edit';

  @override
  String get eventDetailDeleteTooltip => 'Delete';

  @override
  String get eventDeleteConfirmTitle => 'Delete this function?';

  @override
  String get eventDeleteConfirmMessage =>
      'You can delete it only if there are no entries in it.';

  @override
  String get eventDeleteBlockedHasEntries =>
      'Please delete the entries in this function first before deleting it.';
}
