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
  String get settingsTextSizeTitle => 'अक्षरों का आकार';

  @override
  String get settingsTextSizeSmall => 'छोटा';

  @override
  String get settingsTextSizeMedium => 'मध्यम';

  @override
  String get settingsTextSizeLarge => 'बड़ा';

  @override
  String get settingsTextSizeExtraLarge => 'बहुत बड़ा';

  @override
  String get settingsAboutTitle => 'ऐप के बारे में';

  @override
  String get settingsVersionLabel => 'वर्ज़न';

  @override
  String get changeLanguageTooltip => 'भाषा बदलें';

  @override
  String get commonBackTooltip => 'वापस जाएं';

  @override
  String get commonDismissTooltip => 'बंद करें';

  @override
  String get datePickerPreviousMonth => 'पिछला महीना';

  @override
  String get datePickerNextMonth => 'अगला महीना';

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

  @override
  String get addEntryTitle => 'नई एंट्री';

  @override
  String get addEntryReceivedFrom => 'किससे मिला';

  @override
  String get addEntryGivenTo => 'किसे दिया';

  @override
  String get addEntrySearchHint => 'व्यक्ति खोजें या जोड़ें';

  @override
  String addEntryLastExchangeLine(
    String amount,
    String eventTitle,
    String year,
  ) {
    return 'पिछली बार: $amount · $eventTitle · $year';
  }

  @override
  String get addEntryChangePersonButton => 'बदलें';

  @override
  String addEntryAddNewPersonRow(String name) {
    return '+ \"$name\" को नए व्यक्ति के रूप में जोड़ें';
  }

  @override
  String get addEntryNewPersonHeading => 'नए व्यक्ति का विवरण';

  @override
  String get addEntryPersonNameLabel => 'नाम';

  @override
  String get addEntryPersonVillageLabel => 'गाँव / शहर (ज़रूरी नहीं)';

  @override
  String get addEntryPersonPhoneLabel => 'फ़ोन नंबर (ज़रूरी नहीं)';

  @override
  String get addEntryAddPersonButton => 'व्यक्ति जोड़ें';

  @override
  String get addEntryPersonNameRequiredError => 'कृपया व्यक्ति का नाम लिखें।';

  @override
  String get addEntryDuplicateTitle => 'क्या यह वही व्यक्ति पहले से लिखे हैं?';

  @override
  String get addEntryDuplicateSubtitle =>
      'आपकी किताब में मिलते-जुलते नाम मिले हैं।';

  @override
  String get addEntryDuplicateSamePersonButton => 'हाँ, यही व्यक्ति';

  @override
  String get addEntryDuplicateAddNewButton => 'नहीं, नए जोड़ें';

  @override
  String addEntryReturnHintMessage(
    String name,
    String amount,
    String eventTitle,
    String year,
  ) {
    return '$name ने $eventTitle ($year) में आपको $amount दिए थे। $amount या ज़्यादा दें?';
  }

  @override
  String addEntryReturnHintUseButton(String amount) {
    return '$amount चुनें';
  }

  @override
  String addEntryGivenHintMessage(
    String name,
    String amount,
    String eventTitle,
    String year,
  ) {
    return 'आपने $eventTitle ($year) में $name को $amount दिए थे।';
  }

  @override
  String get addEntryKindCash => 'नकद';

  @override
  String get addEntryKindGift => 'उपहार';

  @override
  String get addEntryAmountLabel => 'रकम';

  @override
  String get addEntryBackspaceTooltip => 'अंक मिटाएं';

  @override
  String get addEntryGiftLabel => 'उपहार का विवरण';

  @override
  String get addEntryGiftHint => 'उपहार, जैसे चांदी का सिक्का या साड़ी';

  @override
  String get addEntryRelationLabel => 'रिश्ता';

  @override
  String get relationMama => 'मामा';

  @override
  String get relationKaka => 'चाचा / काका';

  @override
  String get relationFriend => 'दोस्त';

  @override
  String get relationNeighbour => 'पड़ोसी';

  @override
  String get relationOther => 'अन्य';

  @override
  String get addEntryNoteLabel => 'नोट (ज़रूरी नहीं)';

  @override
  String get addEntryNoteHint => 'जैसे लिफ़ाफ़े पर लिखा नोट';

  @override
  String get addEntrySaveAndNextButton => 'सेव और आगे';

  @override
  String get addEntrySavedShort => 'सेव हो गया';

  @override
  String addEntrySavedWithSummary(String name, String value) {
    return 'सेव हुआ: $name $value';
  }

  @override
  String get commonUndo => 'वापस लें';

  @override
  String get addEntryValidationError =>
      'कृपया व्यक्ति और रकम या उपहार का विवरण जांचें।';

  @override
  String get editEntryTitle => 'एंट्री बदलें';

  @override
  String get editEntrySaveChangesButton => 'बदलाव सेव करें';

  @override
  String get editEntryDeleteButton => 'एंट्री हटाएं';

  @override
  String get editEntryDeleteConfirmTitle => 'क्या यह एंट्री हटानी है?';

  @override
  String editEntryDeleteConfirmMessage(String name, String value) {
    return '$name ($value) की एंट्री हटाएं?';
  }

  @override
  String get entryDeletedBanner => 'एंट्री हटा दी गई';

  @override
  String get entrySearchHint => 'नाम, गाँव, उपहार या रकम खोजें';

  @override
  String get entrySortLatest => 'सबसे नया पहले';

  @override
  String get entrySortNameAZ => 'नाम (A–Z / अ–ज्ञ)';

  @override
  String get entrySortAmountHigh => 'ज़्यादा रकम पहले';

  @override
  String entryFilteredSummary(
    int shownCount,
    int totalCount,
    String totalCash,
  ) {
    return '$totalCount में से $shownCount एंट्री · $totalCash';
  }

  @override
  String get entrySearchEmptyMessage =>
      'आपकी खोज के अनुसार कोई एंट्री नहीं मिली।';

  @override
  String get entrySearchResetButton => 'खोज रीसेट करें';

  @override
  String get entryDirectionReceivedBadge => 'मिला';

  @override
  String get entryDirectionGivenBadge => 'दिया';

  @override
  String get peopleSearchHint => 'नाम, गाँव या फ़ोन नंबर खोजें';

  @override
  String peopleCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
      zero: '0 लोग',
    );
    return '$_temp0';
  }

  @override
  String get peopleSearchEmptyTitle => 'आपकी खोज से कोई व्यक्ति नहीं मिला';

  @override
  String get peopleSearchEmptyMessage =>
      'कोई दूसरा नाम, गाँव या फ़ोन नंबर खोजें।';

  @override
  String get peopleAddPersonSheetTitle => 'व्यक्ति जोड़ें';

  @override
  String get peopleEditPersonTitle => 'व्यक्ति की जानकारी बदलें';

  @override
  String get personHistoryCallButton => 'कॉल करें';

  @override
  String get personHistoryCallError => 'फ़ोन डायलर नहीं खुल सका।';

  @override
  String get personHistoryTotalReceived => 'कुल मिला';

  @override
  String get personHistoryTotalGiven => 'कुल दिया';

  @override
  String personHistoryLastReceived(
    String value,
    String eventTitle,
    String date,
  ) {
    return 'आखिरी बार मिला: $value · $eventTitle · $date';
  }

  @override
  String personHistoryLastGiven(String value, String eventTitle, String date) {
    return 'आखिरी बार दिया: $value · $eventTitle · $date';
  }

  @override
  String get personHistoryAddEntryButton => 'इस व्यक्ति के लिए एंट्री जोड़ें';

  @override
  String get personHistoryTimelineHeading => 'व्यवहार इतिहास';

  @override
  String get personHistoryNoEntries =>
      'इस व्यक्ति के साथ अभी कोई एंट्री नहीं है।';

  @override
  String get personHistoryNotFound => 'यह व्यक्ति नहीं मिला।';

  @override
  String get personDeleteConfirmTitle => 'क्या इस व्यक्ति को हटाना है?';

  @override
  String personDeleteConfirmMessage(String name) {
    return '$name को तभी हटाया जा सकता है जब उनकी कोई एंट्री न हो।';
  }

  @override
  String get personDeleteBlockedHasEntries =>
      'पहले इस व्यक्ति की सभी एंट्रियाँ हटाएँ, फिर उन्हें हटाएँ।';

  @override
  String get personFunctionPickerTitle => 'प्रसंग चुनें';

  @override
  String get personFunctionPickerSearchHint => 'प्रसंग खोजें';

  @override
  String get personFunctionPickerEmpty => 'कोई प्रसंग नहीं मिला।';

  @override
  String get personFunctionPickerCreateHint =>
      'पहले प्रसंग टैब से नया प्रसंग बनाएँ।';

  @override
  String get personPickFromContactsButton => 'कॉन्टैक्ट्स से चुनें';

  @override
  String get personContactPermissionDenied =>
      'फ़ोन नंबर चुनने के लिए कॉन्टैक्ट्स की अनुमति ज़रूरी है।';

  @override
  String get personContactOpenSettingsButton => 'सेटिंग्स';

  @override
  String get personContactNoPhoneError =>
      'चुने गए कॉन्टैक्ट में कोई फ़ोन नंबर नहीं है।';

  @override
  String get personContactChooseNumberTitle => 'फ़ोन नंबर चुनें';

  @override
  String get personContactPickerError => 'कॉन्टैक्ट्स नहीं खुल सके।';
}
