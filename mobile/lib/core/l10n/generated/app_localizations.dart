import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Vevahar Book – Shagun & Chandlo Diary'**
  String get appTitle;

  /// Heading on the first-launch language picker
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePickerTitle;

  /// Helper text under the language picker heading
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get languagePickerSubtitle;

  /// Gujarati language option button label
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી'**
  String get languageGujarati;

  /// Hindi language option button label
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// English language option button label
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Bottom navigation label and screen title for family functions/events
  ///
  /// In en, this message translates to:
  /// **'Functions'**
  String get navFunctions;

  /// Bottom navigation label and screen title for people directory
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get navPeople;

  /// Bottom navigation label and screen title for settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Empty-state headline on Functions placeholder screen
  ///
  /// In en, this message translates to:
  /// **'No functions yet'**
  String get functionsEmptyTitle;

  /// Empty-state message on Functions placeholder screen
  ///
  /// In en, this message translates to:
  /// **'Weddings and family functions you add will appear here.'**
  String get functionsEmptyMessage;

  /// Empty-state headline on People placeholder screen
  ///
  /// In en, this message translates to:
  /// **'No people added yet'**
  String get peopleEmptyTitle;

  /// Empty-state message on People placeholder screen
  ///
  /// In en, this message translates to:
  /// **'Relatives, friends, and guests you record will appear here.'**
  String get peopleEmptyMessage;

  /// Language section heading in Settings
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsLanguageTitle;

  /// Language section description in Settings
  ///
  /// In en, this message translates to:
  /// **'Choose the language for buttons and labels.'**
  String get settingsLanguageSubtitle;

  /// Label indicating the currently active language
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get settingsSelectedBadge;

  /// Title for the glass effect toggle switch in Settings
  ///
  /// In en, this message translates to:
  /// **'Glass effect'**
  String get settingsGlassTitle;

  /// Helper description for the glass effect toggle switch in Settings
  ///
  /// In en, this message translates to:
  /// **'Soft frosted look for header and bottom bar. Turn off for faster speed on older phones.'**
  String get settingsGlassSubtitle;

  /// Section label for theme and glass settings
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// Row label for selecting light/dark/automatic theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// System/automatic theme option
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsThemeAutomatic;

  /// Short app name shown during the opening splash reveal
  ///
  /// In en, this message translates to:
  /// **'Vevahar Book'**
  String get splashAppName;

  /// Tagline shown below app name during opening splash reveal
  ///
  /// In en, this message translates to:
  /// **'Shagun & Chandlo Diary'**
  String get splashTagline;

  /// Title for the opening book animation toggle in Settings
  ///
  /// In en, this message translates to:
  /// **'Opening animation'**
  String get settingsOpeningAnimationTitle;

  /// Subtitle explaining the opening animation toggle in Settings
  ///
  /// In en, this message translates to:
  /// **'Play book-opening animation on launch'**
  String get settingsOpeningAnimationSubtitle;

  /// Section label for app information
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// Label for app version row in About section
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// Tooltip for top-right language switcher icon button
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguageTooltip;

  /// Quick-select button for today in custom date picker
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get datePickerToday;

  /// Quick-select button for yesterday in custom date picker
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get datePickerYesterday;

  /// Quick-select button for tomorrow in custom date picker
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get datePickerTomorrow;

  /// Confirm button in custom date picker
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get datePickerSelect;

  /// Generic loading indicator label
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Fallback error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonGenericError;

  /// Section heading for upcoming functions
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get functionsUpcomingSection;

  /// Section heading for past functions
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get functionsPastSection;

  /// Button label to create a new function
  ///
  /// In en, this message translates to:
  /// **'Create function'**
  String get functionsCreateButton;

  /// Short label on a hosted function card
  ///
  /// In en, this message translates to:
  /// **'At my home'**
  String get functionDirectionHostedShort;

  /// Short label on an attended function card
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get functionDirectionAttendedShort;

  /// Number of entries in a function
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 entries} =1{1 entry} other{{count} entries}}'**
  String functionEntryCount(int count);

  /// Number of gift entries in a function
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 gifts} =1{1 gift} other{{count} gifts}}'**
  String functionGiftCount(int count);

  /// Label for total cash received at a hosted function
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get functionTotalCashReceived;

  /// Label for total cash in function summary
  ///
  /// In en, this message translates to:
  /// **'Total cash'**
  String get functionTotalCash;

  /// Wedding event type label
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get eventTypeWedding;

  /// Engagement event type label
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get eventTypeEngagement;

  /// Housewarming event type label
  ///
  /// In en, this message translates to:
  /// **'Housewarming'**
  String get eventTypeHousewarming;

  /// Baby shower event type label
  ///
  /// In en, this message translates to:
  /// **'Baby shower'**
  String get eventTypeBabyShower;

  /// Memorial event type label
  ///
  /// In en, this message translates to:
  /// **'Memorial'**
  String get eventTypeMemorial;

  /// Other event type label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventTypeOther;

  /// Screen title when creating a function
  ///
  /// In en, this message translates to:
  /// **'Create function'**
  String get eventFormCreateTitle;

  /// Screen title when editing a function
  ///
  /// In en, this message translates to:
  /// **'Edit function'**
  String get eventFormEditTitle;

  /// Section label for event type tiles
  ///
  /// In en, this message translates to:
  /// **'Type of function'**
  String get eventFormTypeLabel;

  /// Section label for hosted vs attended choice
  ///
  /// In en, this message translates to:
  /// **'Where was the function?'**
  String get eventFormDirectionLabel;

  /// Plain-language option for hosted event
  ///
  /// In en, this message translates to:
  /// **'Function at my home'**
  String get eventDirectionHostedOption;

  /// Plain-language option for attended event
  ///
  /// In en, this message translates to:
  /// **'I attended a function'**
  String get eventDirectionAttendedOption;

  /// Label for function title input
  ///
  /// In en, this message translates to:
  /// **'Function name'**
  String get eventFormTitleLabel;

  /// Hint for function title input
  ///
  /// In en, this message translates to:
  /// **'e.g. Rameshbhai\'s Wedding'**
  String get eventFormTitleHint;

  /// Label for function date picker
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventFormDateLabel;

  /// Label for optional function place input
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get eventFormPlaceLabel;

  /// Hint for function place input
  ///
  /// In en, this message translates to:
  /// **'e.g. Rajkot or Wadi name'**
  String get eventFormPlaceHint;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventFormSaveButton;

  /// Validation error when function title is blank
  ///
  /// In en, this message translates to:
  /// **'Please enter a function name.'**
  String get eventFormTitleRequiredError;

  /// Error shown when changing event direction with active entries
  ///
  /// In en, this message translates to:
  /// **'Cannot switch between home and attended after entries are added.'**
  String get eventFormDirectionChangeBlockedError;

  /// Heading for function summary card
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get eventDetailSummaryTitle;

  /// Heading above entries list on function detail screen
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get eventDetailEntriesHeading;

  /// Empty state for entries on function detail screen
  ///
  /// In en, this message translates to:
  /// **'No entries recorded for this function yet.'**
  String get eventDetailNoEntries;

  /// Primary button label on function detail screen
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get eventDetailAddEntryButton;

  /// Temporary snackbar message when Add entry is tapped
  ///
  /// In en, this message translates to:
  /// **'Add entry screen is coming soon.'**
  String get eventDetailAddEntryComingSoon;

  /// Shown if the event was deleted or missing
  ///
  /// In en, this message translates to:
  /// **'This function could not be found.'**
  String get eventDetailNotFound;

  /// Tooltip for edit function action
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get eventDetailEditTooltip;

  /// Tooltip for delete function action
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get eventDetailDeleteTooltip;

  /// Confirmation dialog title when deleting a function
  ///
  /// In en, this message translates to:
  /// **'Delete this function?'**
  String get eventDeleteConfirmTitle;

  /// Confirmation dialog body when deleting a function
  ///
  /// In en, this message translates to:
  /// **'You can delete it only if there are no entries in it.'**
  String get eventDeleteConfirmMessage;

  /// Message shown when soft-delete is rejected because active entries exist
  ///
  /// In en, this message translates to:
  /// **'Please delete the entries in this function first before deleting it.'**
  String get eventDeleteBlockedHasEntries;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
