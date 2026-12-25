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
  String get settingsTextSizeTitle => 'Text size';

  @override
  String get settingsTextSizeSmall => 'Small';

  @override
  String get settingsTextSizeMedium => 'Medium';

  @override
  String get settingsTextSizeLarge => 'Large';

  @override
  String get settingsTextSizeExtraLarge => 'Extra large';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get changeLanguageTooltip => 'Change language';

  @override
  String get commonBackTooltip => 'Back';

  @override
  String get commonDismissTooltip => 'Dismiss';

  @override
  String get datePickerPreviousMonth => 'Previous month';

  @override
  String get datePickerNextMonth => 'Next month';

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

  @override
  String get addEntryTitle => 'Add entry';

  @override
  String get addEntryReceivedFrom => 'Received from';

  @override
  String get addEntryGivenTo => 'Given to';

  @override
  String get addEntrySearchHint => 'Search or add person';

  @override
  String addEntryLastExchangeLine(
    String amount,
    String eventTitle,
    String year,
  ) {
    return 'Last: $amount · $eventTitle · $year';
  }

  @override
  String get addEntryChangePersonButton => 'Change';

  @override
  String addEntryAddNewPersonRow(String name) {
    return '+ Add \"$name\" as new person';
  }

  @override
  String get addEntryNewPersonHeading => 'New person details';

  @override
  String get addEntryPersonNameLabel => 'Name';

  @override
  String get addEntryPersonVillageLabel => 'Village / City (optional)';

  @override
  String get addEntryPersonPhoneLabel => 'Phone number (optional)';

  @override
  String get addEntryAddPersonButton => 'Add person';

  @override
  String get addEntryPersonNameRequiredError => 'Please enter a person name.';

  @override
  String get addEntryDuplicateTitle => 'Same person already in book?';

  @override
  String get addEntryDuplicateSubtitle =>
      'We found matching names in your book.';

  @override
  String get addEntryDuplicateSamePersonButton => 'Yes, same person';

  @override
  String get addEntryDuplicateAddNewButton => 'No, add as new';

  @override
  String addEntryReturnHintMessage(
    String name,
    String amount,
    String eventTitle,
    String year,
  ) {
    return '$name gave you $amount at $eventTitle ($year). Give $amount or more?';
  }

  @override
  String addEntryReturnHintUseButton(String amount) {
    return 'Use $amount';
  }

  @override
  String addEntryGivenHintMessage(
    String name,
    String amount,
    String eventTitle,
    String year,
  ) {
    return 'You gave $name $amount at $eventTitle ($year).';
  }

  @override
  String get addEntryKindCash => 'Cash';

  @override
  String get addEntryKindGift => 'Gift';

  @override
  String get addEntryAmountLabel => 'Amount';

  @override
  String get addEntryBackspaceTooltip => 'Delete digit';

  @override
  String get addEntryGiftLabel => 'Gift details';

  @override
  String get addEntryGiftHint => 'Gift, for example silver coin or saree';

  @override
  String get addEntryRelationLabel => 'Relation';

  @override
  String get relationMama => 'Mama';

  @override
  String get relationKaka => 'Kaka';

  @override
  String get relationFriend => 'Friend';

  @override
  String get relationNeighbour => 'Neighbour';

  @override
  String get relationOther => 'Other';

  @override
  String get addEntryNoteLabel => 'Note (optional)';

  @override
  String get addEntryNoteHint => 'e.g. Envelope note';

  @override
  String get addEntrySaveAndNextButton => 'Save & next';

  @override
  String get addEntrySavedShort => 'Saved';

  @override
  String addEntrySavedWithSummary(String name, String value) {
    return 'Saved: $name $value';
  }

  @override
  String get commonUndo => 'Undo';

  @override
  String get addEntryValidationError =>
      'Please check the person and amount or gift details.';

  @override
  String get editEntryTitle => 'Edit entry';

  @override
  String get editEntrySaveChangesButton => 'Save changes';

  @override
  String get editEntryDeleteButton => 'Delete entry';

  @override
  String get editEntryDeleteConfirmTitle => 'Delete this entry?';

  @override
  String editEntryDeleteConfirmMessage(String name, String value) {
    return 'Delete entry for $name ($value)?';
  }

  @override
  String get entryDeletedBanner => 'Entry deleted';

  @override
  String get entrySearchHint => 'Search name, village, gift, or amount';

  @override
  String get entrySortLatest => 'Latest first';

  @override
  String get entrySortNameAZ => 'Name A to Z';

  @override
  String get entrySortAmountHigh => 'Amount high to low';

  @override
  String entryFilteredSummary(
    int shownCount,
    int totalCount,
    String totalCash,
  ) {
    return '$shownCount of $totalCount entries · $totalCash';
  }

  @override
  String get entrySearchEmptyMessage => 'No entries match your search.';

  @override
  String get entrySearchResetButton => 'Reset search';

  @override
  String get entryDirectionReceivedBadge => 'Received';

  @override
  String get entryDirectionGivenBadge => 'Given';

  @override
  String get peopleSearchHint => 'Search name, village, or phone';

  @override
  String peopleCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: '0 people',
    );
    return '$_temp0';
  }

  @override
  String get peopleSearchEmptyTitle => 'No people match your search';

  @override
  String get peopleSearchEmptyMessage =>
      'Try another name, village, or phone number.';

  @override
  String get peopleAddPersonSheetTitle => 'Add person';

  @override
  String get peopleEditPersonTitle => 'Edit person';

  @override
  String get personHistoryCallButton => 'Call';

  @override
  String get personHistoryCallError => 'Could not open the phone dialer.';

  @override
  String get personHistoryTotalReceived => 'Total received';

  @override
  String get personHistoryTotalGiven => 'Total given';

  @override
  String personHistoryLastReceived(
    String value,
    String eventTitle,
    String date,
  ) {
    return 'Last received: $value · $eventTitle · $date';
  }

  @override
  String personHistoryLastGiven(String value, String eventTitle, String date) {
    return 'Last given: $value · $eventTitle · $date';
  }

  @override
  String get personHistoryAddEntryButton => 'Add entry for this person';

  @override
  String get personHistoryTimelineHeading => 'Vyavahar timeline';

  @override
  String get personHistoryNoEntries => 'No entries with this person yet.';

  @override
  String get personHistoryNotFound => 'This person could not be found.';

  @override
  String get personDeleteConfirmTitle => 'Delete this person?';

  @override
  String personDeleteConfirmMessage(String name) {
    return 'You can delete $name only if there are no entries for them.';
  }

  @override
  String get personDeleteBlockedHasEntries =>
      'Please delete the entries for this person first before deleting them.';

  @override
  String get personFunctionPickerTitle => 'Choose a function';

  @override
  String get personFunctionPickerSearchHint => 'Search functions';

  @override
  String get personFunctionPickerEmpty => 'No functions found.';

  @override
  String get personFunctionPickerCreateHint =>
      'Create a function first from the Functions tab.';

  @override
  String get personPickFromContactsButton => 'Pick from contacts';

  @override
  String get personContactPermissionDenied =>
      'Contacts permission is needed to pick a phone number.';

  @override
  String get personContactOpenSettingsButton => 'Settings';

  @override
  String get personContactNoPhoneError =>
      'The selected contact has no phone number.';

  @override
  String get personContactChooseNumberTitle => 'Choose phone number';

  @override
  String get personContactPickerError => 'Could not open contacts.';
}
