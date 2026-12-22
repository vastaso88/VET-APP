import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';
import 'regional_defaults.dart';

/// intl locale name of the app language ("it", "en", "en_GB", ...).
String get appIntlLocale => Intl.canonicalizedLocale(AppLocaleHolder.current.toString());

/// A [DateFormat] in the app language. Loads the locale's data on first use,
/// so callers never have to think about `initializeDateFormatting`.
///
/// Italian months and weekdays come out lowercase ("mag", "lunedì"), exactly
/// as the app has always shown them; capitalise at the call site if needed.
DateFormat appDateFormat(String pattern) {
  final name = appIntlLocale;
  var loaded = false;
  try {
    loaded = DateFormat.localeExists(name);
  } catch (_) {
    // Nothing initialised yet (plain unit tests): load below.
  }
  if (!loaded) {
    initializeDateFormatting(name);
  }
  return DateFormat(appLocalizeDatePattern(pattern), name);
}

/// `formatAppDate(date, 'd MMM y')` → "5 mag 2021".
String formatAppDate(DateTime date, String pattern) => appDateFormat(pattern).format(date);

/// Month names of the app language, January first: "gen" … "dic".
List<String> appShortMonths() => appDateFormat('MMM').dateSymbols.SHORTMONTHS;

/// "gennaio" … "dicembre".
List<String> appLongMonths() => appDateFormat('MMMM').dateSymbols.MONTHS;

/// Weekday names, **Monday first** ("lun" … "dom").
List<String> appShortWeekdaysMondayFirst() {
  final symbols = appDateFormat('E').dateSymbols.SHORTWEEKDAYS; // Sunday first
  return [...symbols.sublist(1), symbols.first];
}

/// Column headers of a calendar, Monday first: one capital letter ("L M M G V S D"),
/// two in the languages where one letter makes days alike (French, German,
/// Spanish: "Lu Ma Me Je Ve Sa Di") so each column is told apart.
List<String> appWeekdayHeaderLabels() {
  final language = appIntlLocale.split(RegExp('[_-]')).first;
  final letters = language == 'fr' || language == 'de' || language == 'es' ? 2 : 1;
  String head(String name) {
    final chars = name.runes.where((r) => String.fromCharCode(r).trim().isNotEmpty && String.fromCharCode(r) != '.').take(letters);
    final text = String.fromCharCodes(chars);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  return [for (final name in appShortWeekdaysMondayFirst()) head(name)];
}

/// "lunedì" … "domenica", Monday first.
List<String> appLongWeekdaysMondayFirst() {
  final symbols = appDateFormat('EEEE').dateSymbols.WEEKDAYS; // Sunday first
  return [...symbols.sublist(1), symbols.first];
}

/// The decimal separator of the app language ("," or ".").
String appDecimalSeparator() => NumberFormat.decimalPattern(appIntlLocale).symbols.DECIMAL_SEP;

/// "Mercoledì 9 dicembre", "Wednesday 9 December", "Mittwoch, 9. Dezember":
/// weekday, day and month in the order and form of the app language (intl's
/// own skeleton, not a pattern written by hand), first letter capitalised.
String formatAppWeekdayDayMonth(DateTime date) {
  appDateFormat('d'); // Loads the locale's data when nothing did yet.
  final text = DateFormat.MMMMEEEEd(appIntlLocale).format(date);
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}
