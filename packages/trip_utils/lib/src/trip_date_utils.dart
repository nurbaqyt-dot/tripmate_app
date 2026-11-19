import 'package:intl/intl.dart';

/// Утилиты дат для отображения поездок и расчёта продолжительности.
class TripDateUtils {
  const TripDateUtils._();

  static const String _locale = 'en_US';

  static int daysBetween(DateTime start, DateTime end) {
    return _dateOnly(end).difference(_dateOnly(start)).inDays;
  }

  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy', _locale).format(date);
  }

  static String formatRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      final monthAndDay = DateFormat('MMM d', _locale).format(start);
      return '$monthAndDay — ${end.day}, ${end.year}';
    }

    return '${formatDate(start)} — ${formatDate(end)}';
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', _locale).format(date);
  }

  static String formatNights(DateTime start, DateTime end) {
    final nights = daysBetween(start, end);
    return nights == 1 ? '1 night' : '$nights nights';
  }

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
