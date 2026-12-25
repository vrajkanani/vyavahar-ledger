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

  /// Title for the in-app text size selector in Settings
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSizeTitle;

  /// Small text size option
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsTextSizeSmall;

  /// Default medium text size option
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get settingsTextSizeMedium;

  /// Large text size option
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsTextSizeLarge;

  /// Extra large text size option
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get settingsTextSizeExtraLarge;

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

  /// Tooltip for back navigation icon button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBackTooltip;

  /// Tooltip and semantic label for dismissing a notification banner
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get commonDismissTooltip;

  /// Tooltip for previous month icon button in date picker
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get datePickerPreviousMonth;

  /// Tooltip for next month icon button in date picker
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get datePickerNextMonth;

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

  /// Screen title on Add Entry
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntryTitle;

  /// Direction header label for hosted function entries
  ///
  /// In en, this message translates to:
  /// **'Received from'**
  String get addEntryReceivedFrom;

  /// Direction header label for attended function entries
  ///
  /// In en, this message translates to:
  /// **'Given to'**
  String get addEntryGivenTo;

  /// Hint text for person search box on Add Entry
  ///
  /// In en, this message translates to:
  /// **'Search or add person'**
  String get addEntrySearchHint;

  /// Subtitle showing person's most recent cash exchange in search results
  ///
  /// In en, this message translates to:
  /// **'Last: {amount} · {eventTitle} · {year}'**
  String addEntryLastExchangeLine(
    String amount,
    String eventTitle,
    String year,
  );

  /// Button to clear selected person and search again
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get addEntryChangePersonButton;

  /// Action row shown when search query has no exact name match
  ///
  /// In en, this message translates to:
  /// **'+ Add \"{name}\" as new person'**
  String addEntryAddNewPersonRow(String name);

  /// Heading inside inline new-person creation panel
  ///
  /// In en, this message translates to:
  /// **'New person details'**
  String get addEntryNewPersonHeading;

  /// Name field label in inline new-person panel
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get addEntryPersonNameLabel;

  /// Village field label in inline new-person panel
  ///
  /// In en, this message translates to:
  /// **'Village / City (optional)'**
  String get addEntryPersonVillageLabel;

  /// Phone field label in inline new-person panel
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get addEntryPersonPhoneLabel;

  /// Button inside inline new-person panel to create and select person
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get addEntryAddPersonButton;

  /// Validation message when new person name is blank
  ///
  /// In en, this message translates to:
  /// **'Please enter a person name.'**
  String get addEntryPersonNameRequiredError;

  /// Bottom sheet title when duplicate people are detected
  ///
  /// In en, this message translates to:
  /// **'Same person already in book?'**
  String get addEntryDuplicateTitle;

  /// Bottom sheet description when duplicate people are detected
  ///
  /// In en, this message translates to:
  /// **'We found matching names in your book.'**
  String get addEntryDuplicateSubtitle;

  /// Button to pick an existing matching person
  ///
  /// In en, this message translates to:
  /// **'Yes, same person'**
  String get addEntryDuplicateSamePersonButton;

  /// Button to confirm adding a new person despite duplicate match
  ///
  /// In en, this message translates to:
  /// **'No, add as new'**
  String get addEntryDuplicateAddNewButton;

  /// Suggestion banner on attended function when person previously gave cash
  ///
  /// In en, this message translates to:
  /// **'{name} gave you {amount} at {eventTitle} ({year}). Give {amount} or more?'**
  String addEntryReturnHintMessage(
    String name,
    String amount,
    String eventTitle,
    String year,
  );

  /// Button to fill the suggested return cash amount
  ///
  /// In en, this message translates to:
  /// **'Use {amount}'**
  String addEntryReturnHintUseButton(String amount);

  /// Informational history banner on hosted function when user previously gave cash
  ///
  /// In en, this message translates to:
  /// **'You gave {name} {amount} at {eventTitle} ({year}).'**
  String addEntryGivenHintMessage(
    String name,
    String amount,
    String eventTitle,
    String year,
  );

  /// Segmented tab option for cash entry
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get addEntryKindCash;

  /// Segmented tab option for gift entry
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get addEntryKindGift;

  /// Label above large cash amount display
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get addEntryAmountLabel;

  /// Tooltip and semantic label for number pad backspace key
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get addEntryBackspaceTooltip;

  /// Label for required gift description field
  ///
  /// In en, this message translates to:
  /// **'Gift details'**
  String get addEntryGiftLabel;

  /// Hint for gift description field
  ///
  /// In en, this message translates to:
  /// **'Gift, for example silver coin or saree'**
  String get addEntryGiftHint;

  /// Section label for person relation chips
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get addEntryRelationLabel;

  /// Relation chip: maternal uncle
  ///
  /// In en, this message translates to:
  /// **'Mama'**
  String get relationMama;

  /// Relation chip: paternal uncle
  ///
  /// In en, this message translates to:
  /// **'Kaka'**
  String get relationKaka;

  /// Relation chip: friend
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get relationFriend;

  /// Relation chip: neighbour
  ///
  /// In en, this message translates to:
  /// **'Neighbour'**
  String get relationNeighbour;

  /// Relation chip: other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationOther;

  /// Optional note input label
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get addEntryNoteLabel;

  /// Hint for optional entry note
  ///
  /// In en, this message translates to:
  /// **'e.g. Envelope note'**
  String get addEntryNoteHint;

  /// Bottom action bar button that saves entry and resets for next entry
  ///
  /// In en, this message translates to:
  /// **'Save & next'**
  String get addEntrySaveAndNextButton;

  /// Short confirmation banner after Save returns to detail screen
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get addEntrySavedShort;

  /// Banner message after Save & next with person name and cash/gift summary
  ///
  /// In en, this message translates to:
  /// **'Saved: {name} {value}'**
  String addEntrySavedWithSummary(String name, String value);

  /// Action label to undo a just-saved entry
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// Fallback validation error message when saving an entry
  ///
  /// In en, this message translates to:
  /// **'Please check the person and amount or gift details.'**
  String get addEntryValidationError;

  /// Screen title when editing an existing entry
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntryTitle;

  /// Primary bottom button label in Edit Entry mode
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editEntrySaveChangesButton;

  /// Destructive button label to delete an entry on Edit Entry screen
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get editEntryDeleteButton;

  /// Confirmation dialog title when deleting an entry
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get editEntryDeleteConfirmTitle;

  /// Confirmation dialog body showing person name and amount or gift
  ///
  /// In en, this message translates to:
  /// **'Delete entry for {name} ({value})?'**
  String editEntryDeleteConfirmMessage(String name, String value);

  /// Banner message shown after deleting an entry with Undo button
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeletedBanner;

  /// Placeholder text in search field on Function detail screen
  ///
  /// In en, this message translates to:
  /// **'Search name, village, gift, or amount'**
  String get entrySearchHint;

  /// Sort option ordering entries newest first
  ///
  /// In en, this message translates to:
  /// **'Latest first'**
  String get entrySortLatest;

  /// Sort option ordering entries alphabetically by person name
  ///
  /// In en, this message translates to:
  /// **'Name A to Z'**
  String get entrySortNameAZ;

  /// Sort option ordering entries by highest cash amount first
  ///
  /// In en, this message translates to:
  /// **'Amount high to low'**
  String get entrySortAmountHigh;

  /// Summary line shown while filtering entries on Function detail
  ///
  /// In en, this message translates to:
  /// **'{shownCount} of {totalCount} entries · {totalCash}'**
  String entryFilteredSummary(int shownCount, int totalCount, String totalCash);

  /// Message shown when entry search yields zero matches
  ///
  /// In en, this message translates to:
  /// **'No entries match your search.'**
  String get entrySearchEmptyMessage;

  /// Button label to clear search filter when empty
  ///
  /// In en, this message translates to:
  /// **'Reset search'**
  String get entrySearchResetButton;

  /// Short pill label on a received entry row
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get entryDirectionReceivedBadge;

  /// Short pill label on a given entry row
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get entryDirectionGivenBadge;

  /// Hint text for searching people on the People tab
  ///
  /// In en, this message translates to:
  /// **'Search name, village, or phone'**
  String get peopleSearchHint;

  /// People count subtitle below the People tab large title
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 people} =1{1 person} other{{count} people}}'**
  String peopleCountLabel(int count);

  /// Empty state title when People search returns no rows
  ///
  /// In en, this message translates to:
  /// **'No people match your search'**
  String get peopleSearchEmptyTitle;

  /// Empty state body when People search returns no rows
  ///
  /// In en, this message translates to:
  /// **'Try another name, village, or phone number.'**
  String get peopleSearchEmptyMessage;

  /// Heading inside the Add person bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get peopleAddPersonSheetTitle;

  /// Heading inside the Edit person bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get peopleEditPersonTitle;

  /// Button label to dial a person's phone number
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get personHistoryCallButton;

  /// Banner message if launching tel: link fails
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone dialer.'**
  String get personHistoryCallError;

  /// Label for total money received from a person
  ///
  /// In en, this message translates to:
  /// **'Total received'**
  String get personHistoryTotalReceived;

  /// Label for total money given to a person
  ///
  /// In en, this message translates to:
  /// **'Total given'**
  String get personHistoryTotalGiven;

  /// Summary line showing the newest received entry with this person
  ///
  /// In en, this message translates to:
  /// **'Last received: {value} · {eventTitle} · {date}'**
  String personHistoryLastReceived(
    String value,
    String eventTitle,
    String date,
  );

  /// Summary line showing the newest given entry with this person
  ///
  /// In en, this message translates to:
  /// **'Last given: {value} · {eventTitle} · {date}'**
  String personHistoryLastGiven(String value, String eventTitle, String date);

  /// Primary button on Person History to choose a function and add an entry
  ///
  /// In en, this message translates to:
  /// **'Add entry for this person'**
  String get personHistoryAddEntryButton;

  /// Section heading above entries timeline on Person History
  ///
  /// In en, this message translates to:
  /// **'Vyavahar timeline'**
  String get personHistoryTimelineHeading;

  /// Empty state text when a person has zero entries
  ///
  /// In en, this message translates to:
  /// **'No entries with this person yet.'**
  String get personHistoryNoEntries;

  /// Shown if the person was deleted or missing
  ///
  /// In en, this message translates to:
  /// **'This person could not be found.'**
  String get personHistoryNotFound;

  /// Confirmation dialog title when deleting a person
  ///
  /// In en, this message translates to:
  /// **'Delete this person?'**
  String get personDeleteConfirmTitle;

  /// Confirmation dialog body when deleting a person
  ///
  /// In en, this message translates to:
  /// **'You can delete {name} only if there are no entries for them.'**
  String personDeleteConfirmMessage(String name);

  /// Message shown when deleting a person fails due to active entries
  ///
  /// In en, this message translates to:
  /// **'Please delete the entries for this person first before deleting them.'**
  String get personDeleteBlockedHasEntries;

  /// Title of bottom sheet to pick a function before adding an entry
  ///
  /// In en, this message translates to:
  /// **'Choose a function'**
  String get personFunctionPickerTitle;

  /// Hint text in function picker search field
  ///
  /// In en, this message translates to:
  /// **'Search functions'**
  String get personFunctionPickerSearchHint;

  /// Empty message inside function picker sheet
  ///
  /// In en, this message translates to:
  /// **'No functions found.'**
  String get personFunctionPickerEmpty;

  /// Hint inside function picker sheet when there are no functions
  ///
  /// In en, this message translates to:
  /// **'Create a function first from the Functions tab.'**
  String get personFunctionPickerCreateHint;

  /// Button label inside person add/edit form to pick a contact from device Contacts app
  ///
  /// In en, this message translates to:
  /// **'Pick from contacts'**
  String get personPickFromContactsButton;

  /// Banner message shown if user denies Contacts permission when tapping Pick from contacts
  ///
  /// In en, this message translates to:
  /// **'Contacts permission is needed to pick a phone number.'**
  String get personContactPermissionDenied;

  /// Banner action button to open app settings when Contacts permission is permanently denied
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get personContactOpenSettingsButton;

  /// Banner message when a picked device contact has no phone number
  ///
  /// In en, this message translates to:
  /// **'The selected contact has no phone number.'**
  String get personContactNoPhoneError;

  /// Sheet title when a picked device contact has multiple phone numbers
  ///
  /// In en, this message translates to:
  /// **'Choose phone number'**
  String get personContactChooseNumberTitle;

  /// Fallback banner message when opening device contacts fails
  ///
  /// In en, this message translates to:
  /// **'Could not open contacts.'**
  String get personContactPickerError;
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
