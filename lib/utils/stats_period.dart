import 'date_format.dart';

/// Period options of the Stats selector.
const List<String> statsPeriods = ["Week", "Month", "Year"];

/// The current week, month or year, split into chart points:
/// one per day for Week and Month, one per month for Year.
class StatsPeriod {
  StatsPeriod(this.kind, DateTime now)
    : today = DateTime(now.year, now.month, now.day) {
    switch (kind) {
      case "Week":
        start = DateTime(
          today.year,
          today.month,
          today.day - today.weekday + 1,
        );
        end = DateTime(start.year, start.month, start.day + 7);
        previousStart = DateTime(start.year, start.month, start.day - 7);
      case "Year":
        start = DateTime(today.year, 1, 1);
        end = DateTime(today.year + 1, 1, 1);
        previousStart = DateTime(today.year - 1, 1, 1);
      default:
        start = DateTime(today.year, today.month, 1);
        end = DateTime(today.year, today.month + 1, 1);
        previousStart = DateTime(today.year, today.month - 1, 1);
    }
  }

  /// "Week", "Month" or "Year".
  final String kind;
  final DateTime today;
  late final DateTime start;
  late final DateTime end;
  late final DateTime previousStart;

  bool get isYear => kind == "Year";

  /// Days in the period, or 12 months for Year.
  int get pointCount => isYear ? 12 : daysBetween(start, end);

  /// Points in the previous period (last month may be shorter).
  int get previousPointCount => isYear ? 12 : daysBetween(previousStart, start);

  /// Last point that has already started (the line stops there).
  int get todayPoint => pointOf(today, start);

  /// Chart point of [date], counting from [from].
  int pointOf(DateTime date, DateTime from) {
    if (isYear) return date.month - 1;
    return daysBetween(from, DateTime(date.year, date.month, date.day));
  }

  /// "November 2026", "Nov 23 - 29, 2026", "2026".
  String get label {
    switch (kind) {
      case "Week":
        final last = DateTime(end.year, end.month, end.day - 1);
        final from = shortMonth(start);
        final to = start.month == last.month ? "" : "${shortMonth(last)} ";
        return "$from ${start.day} - $to${last.day}, ${last.year}";
      case "Year":
        return "${start.year}";
      default:
        return "${monthNames[start.month - 1]} ${start.year}";
    }
  }

  /// "This week" / "Last week" for the chart legend.
  String get currentName => "This ${kind.toLowerCase()}";
  String get previousName => "Last ${kind.toLowerCase()}";

  static String shortMonth(DateTime date) =>
      monthNames[date.month - 1].substring(0, 3);

  /// Whole days between two dates, ignoring daylight saving changes.
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
