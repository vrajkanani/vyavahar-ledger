// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'વહેવાર બુક – શગુન અને ચાંદલો ડાયરી';

  @override
  String get languagePickerTitle => 'તમારી ભાષા પસંદ કરો';

  @override
  String get languagePickerSubtitle =>
      'તમે સેટિંગ્સમાંથી ગમે ત્યારે ભાષા બદલી શકશો.';

  @override
  String get languageGujarati => 'ગુજરાતી';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageEnglish => 'English';

  @override
  String get navFunctions => 'પ્રસંગો';

  @override
  String get navPeople => 'લોકો';

  @override
  String get navSettings => 'સેટિંગ્સ';

  @override
  String get functionsEmptyTitle => 'હજુ કોઈ પ્રસંગ નથી';

  @override
  String get functionsEmptyMessage =>
      'તમે ઉમેરેલા લગ્ન અને ઘરના પ્રસંગો અહીં દેખાશે.';

  @override
  String get peopleEmptyTitle => 'હજુ કોઈનું નામ ઉમેર્યું નથી';

  @override
  String get peopleEmptyMessage =>
      'તમે નોંધેલા સગા-સંબંધી અને મિત્રોના નામ અહીં દેખાશે.';

  @override
  String get settingsLanguageTitle => 'એપની ભાષા';

  @override
  String get settingsLanguageSubtitle => 'બટન અને લખાણ માટે ભાષા પસંદ કરો.';

  @override
  String get settingsSelectedBadge => 'પસંદ કરેલ';

  @override
  String get settingsGlassTitle => 'ગ્લાસ ઇફેક્ટ';

  @override
  String get settingsGlassSubtitle =>
      'ઉપર અને નીચેની પટ્ટી પર આછી ઝાંખી અસર. જૂના ફોનમાં ઝડપ વધારવા બંધ કરો.';

  @override
  String get settingsAppearanceTitle => 'દેખાવ';

  @override
  String get settingsThemeTitle => 'થીમ';

  @override
  String get settingsThemeLight => 'લાઇટ';

  @override
  String get settingsThemeDark => 'ડાર્ક';

  @override
  String get settingsThemeAutomatic => 'આપોઆપ';

  @override
  String get splashAppName => 'વહેવાર બુક';

  @override
  String get splashTagline => 'શગુન અને ચાંદલો ડાયરી';

  @override
  String get settingsOpeningAnimationTitle => 'શરૂઆતનું એનિમેશન';

  @override
  String get settingsOpeningAnimationSubtitle =>
      'એપ ખોલતી વખતે બુક ખૂલવાનું એનિમેશન બતાવો';

  @override
  String get settingsAboutTitle => 'એપ વિશે';

  @override
  String get settingsVersionLabel => 'વર્ઝન';

  @override
  String get changeLanguageTooltip => 'ભાષા બદલો';

  @override
  String get datePickerToday => 'આજે';

  @override
  String get datePickerYesterday => 'ગઈકાલે';

  @override
  String get datePickerTomorrow => 'આવતીકાલે';

  @override
  String get datePickerSelect => 'પસંદ કરો';

  @override
  String get commonLoading => 'ખૂલી રહ્યું છે...';

  @override
  String get commonCancel => 'રદ કરો';

  @override
  String get commonDelete => 'હટાવો';

  @override
  String get commonGenericError => 'કંઈક ભૂલ થઈ છે. ફરી પ્રયાસ કરો.';

  @override
  String get functionsUpcomingSection => 'આવનારા પ્રસંગો';

  @override
  String get functionsPastSection => 'જૂના પ્રસંગો';

  @override
  String get functionsCreateButton => 'નવો પ્રસંગ ઉમેરો';

  @override
  String get functionDirectionHostedShort => 'અમારા ઘરનો પ્રસંગ';

  @override
  String get functionDirectionAttendedShort => 'હાજરી આપી';

  @override
  String functionEntryCount(int count) {
    return '$count નોંધ';
  }

  @override
  String functionGiftCount(int count) {
    return '$count ભેટ';
  }

  @override
  String get functionTotalCashReceived => 'કુલ રોકડ મળી';

  @override
  String get functionTotalCash => 'કુલ રોકડ';

  @override
  String get eventTypeWedding => 'લગ્ન';

  @override
  String get eventTypeEngagement => 'સગાઈ';

  @override
  String get eventTypeHousewarming => 'વાસ્તુ';

  @override
  String get eventTypeBabyShower => 'સીમંત';

  @override
  String get eventTypeMemorial => 'બેસણું';

  @override
  String get eventTypeOther => 'અન્ય પ્રસંગ';

  @override
  String get eventFormCreateTitle => 'નવો પ્રસંગ';

  @override
  String get eventFormEditTitle => 'પ્રસંગ સુધારો';

  @override
  String get eventFormTypeLabel => 'પ્રસંગનો પ્રકાર';

  @override
  String get eventFormDirectionLabel => 'પ્રસંગ ક્યાં હતો?';

  @override
  String get eventDirectionHostedOption => 'મારા ઘરે પ્રસંગ છે';

  @override
  String get eventDirectionAttendedOption => 'બીજાના પ્રસંગમાં હાજરી આપી';

  @override
  String get eventFormTitleLabel => 'પ્રસંગનું નામ';

  @override
  String get eventFormTitleHint => 'દા.ત. રમેશભાઈના લગ્ન';

  @override
  String get eventFormDateLabel => 'તારીખ';

  @override
  String get eventFormPlaceLabel => 'સ્થળ (જરૂરી નથી)';

  @override
  String get eventFormPlaceHint => 'દા.ત. રાજકોટ અથવા વાડીનું નામ';

  @override
  String get eventFormSaveButton => 'સેવ કરો';

  @override
  String get eventFormTitleRequiredError => 'કૃપા કરીને પ્રસંગનું નામ લખો.';

  @override
  String get eventFormDirectionChangeBlockedError =>
      'નોંધ ઉમેર્યા પછી ઘરનો/બહારનો પ્રસંગ બદલી શકાતો નથી.';

  @override
  String get eventDetailSummaryTitle => 'સારાંશ';

  @override
  String get eventDetailEntriesHeading => 'નોંધો';

  @override
  String get eventDetailNoEntries => 'આ પ્રસંગમાં હજુ કોઈ નોંધ લખી નથી.';

  @override
  String get eventDetailAddEntryButton => 'નોંધ ઉમેરો';

  @override
  String get eventDetailAddEntryComingSoon =>
      'નોંધ ઉમેરવાની સુવિધા ટૂંક સમયમાં આવશે.';

  @override
  String get eventDetailNotFound => 'આ પ્રસંગ મળ્યો નથી.';

  @override
  String get eventDetailEditTooltip => 'સુધારો';

  @override
  String get eventDetailDeleteTooltip => 'હટાવો';

  @override
  String get eventDeleteConfirmTitle => 'શું આ પ્રસંગ હટાવવો છે?';

  @override
  String get eventDeleteConfirmMessage =>
      'જો આ પ્રસંગમાં કોઈ નોંધ ન હોય તો જ તે હટાવી શકાશે.';

  @override
  String get eventDeleteBlockedHasEntries =>
      'આ પ્રસંગ હટાવતા પહેલાં તેમાં રહેલી બધી નોંધો હટાવો.';
}
