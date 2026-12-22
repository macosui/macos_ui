import 'package:intl/intl.dart' show DateFormat, Intl, NumberFormat;
import 'package:macos_ui/src/library.dart';

/// Returns the first day of the week in the current locale, from `0` for
/// Sunday through `6` for Saturday.
///
/// Returns `0` when the app has not loaded date data for the locale.
int firstDayOfWeekIndexOf(BuildContext context) {
  try {
    final locale = _verifiedLocale(context, DateFormat.localeExists);
    if (locale == null) return 0;
    final symbols = DateFormat.yMMMMEEEEd(locale).dateSymbols;
    // FIRSTDAYOFWEEK counts from 0 for Monday.
    return (symbols.FIRSTDAYOFWEEK + 1) % 7;
  } on Exception {
    // intl throws when no date data has been loaded.
    return 0;
  }
}

/// Formats [value] with the digits of the current locale.
///
/// The [pattern] is a [NumberFormat] pattern. Use `'00'` to pad to two digits.
String formatNumber(BuildContext context, int value, {String pattern = '0'}) {
  final locale = _verifiedLocale(context, NumberFormat.localeExists);
  return NumberFormat(pattern, locale ?? 'en_US').format(value);
}

String? _verifiedLocale(
  BuildContext context,
  bool Function(String) localeExists,
) => Intl.verifiedLocale(
  Localizations.localeOf(context).toString(),
  localeExists,
  onFailure: (_) => null,
);
