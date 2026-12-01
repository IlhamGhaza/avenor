import 'package:intl/intl.dart';

/// Locale-aware date, time, and number formatting (`M0-09`).
abstract final class AvenorFormatters {
  static String formatDate(DateTime dt, String locale) {
    return DateFormat.yMMMd(locale).format(dt.toLocal());
  }

  static String formatDateTime(DateTime dt, String locale) {
    return DateFormat.yMMMd(locale).add_Hm().format(dt.toLocal());
  }

  static String formatTime(DateTime dt, String locale) {
    return DateFormat.Hm(locale).format(dt.toLocal());
  }

  static String formatNumber(num value, String locale) {
    return NumberFormat.decimalPattern(locale).format(value);
  }
}
