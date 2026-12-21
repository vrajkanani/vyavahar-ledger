// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'व्यवहार बुक – शगुन और चांदलो डायरी';

  @override
  String get languagePickerTitle => 'अपनी भाषा चुनें';

  @override
  String get languagePickerSubtitle =>
      'आप सेटिंग्स से कभी भी भाषा बदल सकते हैं।';

  @override
  String get languageGujarati => 'ગુજરાતી';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageEnglish => 'English';

  @override
  String get navFunctions => 'समारोह';

  @override
  String get navPeople => 'लोग';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get functionsEmptyTitle => 'अभी कोई समारोह नहीं है';

  @override
  String get functionsEmptyMessage =>
      'आपके जोड़े गए शादी और परिवार के कार्यक्रम यहाँ दिखेंगे।';

  @override
  String get peopleEmptyTitle => 'अभी कोई नाम नहीं जोड़ा गया है';

  @override
  String get peopleEmptyMessage =>
      'आपके लिखे गए रिश्तेदार और दोस्त यहाँ दिखेंगे।';

  @override
  String get settingsLanguageTitle => 'ऐप की भाषा';

  @override
  String get settingsLanguageSubtitle => 'बटन और लिखावट के लिए भाषा चुनें।';

  @override
  String get settingsSelectedBadge => 'चुनी हुई';

  @override
  String get settingsGlassTitle => 'ग्लास इफ़ेक्ट';

  @override
  String get settingsGlassSubtitle =>
      'ऊपर और नीचे की पट्टी पर हल्का फ़्रॉस्टेड लुक। पुराने फ़ोन में तेज़ चलने के लिए इसे बंद करें।';

  @override
  String get settingsAppearanceTitle => 'दिखावट';

  @override
  String get settingsThemeTitle => 'थीम';

  @override
  String get settingsThemeLight => 'लाइट';

  @override
  String get settingsThemeDark => 'डार्क';

  @override
  String get settingsThemeAutomatic => 'अपने आप';

  @override
  String get splashAppName => 'व्यवहार बुक';

  @override
  String get splashTagline => 'शगुन और चांदलो डायरी';

  @override
  String get settingsOpeningAnimationTitle => 'ओपनिंग एनिमेशन';

  @override
  String get settingsOpeningAnimationSubtitle =>
      'ऐप खोलते समय किताब खुलने का एनिमेशन दिखाएं';

  @override
  String get settingsAboutTitle => 'ऐप के बारे में';

  @override
  String get settingsVersionLabel => 'वर्ज़न';

  @override
  String get changeLanguageTooltip => 'भाषा बदलें';

  @override
  String get datePickerToday => 'आज';

  @override
  String get datePickerYesterday => 'कल (बीता)';

  @override
  String get datePickerTomorrow => 'कल (आने वाला)';

  @override
  String get datePickerSelect => 'चुनें';

  @override
  String get commonLoading => 'खुल रहा है...';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonDelete => 'हटाएं';

  @override
  String get commonGenericError => 'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।';

  @override
  String get functionsUpcomingSection => 'आने वाले समारोह';

  @override
  String get functionsPastSection => 'पुराने समारोह';

  @override
  String get functionsCreateButton => 'नया समारोह जोड़ें';

  @override
  String get functionDirectionHostedShort => 'हमारे घर का समारोह';

  @override
  String get functionDirectionAttendedShort => 'शामिल हुए';

  @override
  String functionEntryCount(int count) {
    return '$count एंट्री';
  }

  @override
  String functionGiftCount(int count) {
    return '$count भेंट';
  }

  @override
  String get functionTotalCashReceived => 'कुल नकद मिला';

  @override
  String get functionTotalCash => 'कुल नकद';

  @override
  String get eventTypeWedding => 'शादी';

  @override
  String get eventTypeEngagement => 'सगाई';

  @override
  String get eventTypeHousewarming => 'गृह प्रवेश';

  @override
  String get eventTypeBabyShower => 'गोद भराई';

  @override
  String get eventTypeMemorial => 'शोक सभा';

  @override
  String get eventTypeOther => 'अन्य समारोह';

  @override
  String get eventFormCreateTitle => 'नया समारोह';

  @override
  String get eventFormEditTitle => 'समारोह बदलें';

  @override
  String get eventFormTypeLabel => 'समारोह का प्रकार';

  @override
  String get eventFormDirectionLabel => 'समारोह कहाँ था?';

  @override
  String get eventDirectionHostedOption => 'मेरे घर पर समारोह है';

  @override
  String get eventDirectionAttendedOption => 'दूसरे के समारोह में शामिल हुए';

  @override
  String get eventFormTitleLabel => 'समारोह का नाम';

  @override
  String get eventFormTitleHint => 'जैसे रमेशभाई की शादी';

  @override
  String get eventFormDateLabel => 'तारीख';

  @override
  String get eventFormPlaceLabel => 'जगह (ज़रूरी नहीं)';

  @override
  String get eventFormPlaceHint => 'जैसे राजकोट या हॉल का नाम';

  @override
  String get eventFormSaveButton => 'सेव करें';

  @override
  String get eventFormTitleRequiredError => 'कृपया समारोह का नाम लिखें।';

  @override
  String get eventFormDirectionChangeBlockedError =>
      'एंट्री जुड़ने के बाद घर या बाहर का प्रकार नहीं बदला जा सकता।';

  @override
  String get eventDetailSummaryTitle => 'सारांश';

  @override
  String get eventDetailEntriesHeading => 'एंट्री';

  @override
  String get eventDetailNoEntries =>
      'इस समारोह में अभी कोई एंट्री नहीं लिखी गई है।';

  @override
  String get eventDetailAddEntryButton => 'एंट्री जोड़ें';

  @override
  String get eventDetailAddEntryComingSoon =>
      'एंट्री जोड़ने की सुविधा जल्द ही आएगी।';

  @override
  String get eventDetailNotFound => 'यह समारोह नहीं मिला।';

  @override
  String get eventDetailEditTooltip => 'बदलें';

  @override
  String get eventDetailDeleteTooltip => 'हटाएं';

  @override
  String get eventDeleteConfirmTitle => 'क्या यह समारोह हटाना है?';

  @override
  String get eventDeleteConfirmMessage =>
      'अगर इस समारोह में कोई एंट्री नहीं है, तभी इसे हटाया जा सकता है।';

  @override
  String get eventDeleteBlockedHasEntries =>
      'इस समारोह को हटाने से पहले इसकी सभी एंट्री हटाएं।';
}
