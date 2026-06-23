import '../data/models/daily_sleep.dart';
import '../data/models/daily_steps.dart';

/// Pure functions that turn 7-day series into the numbers shown on the
/// Insights screen. No Flutter, no I/O — fully unit-testable.

/// Mean steps per day. Returns 0 for an empty series.
double averageSteps(List<DailySteps> week) {
  if (week.isEmpty) return 0;
  final total = week.fold<int>(0, (sum, d) => sum + d.steps);
  return total / week.length;
}

/// Mean sleep per night, rounded to the nearest minute. Zero for empty.
Duration averageSleep(List<DailySleep> week) {
  if (week.isEmpty) return Duration.zero;
  final totalMinutes = week.fold<int>(0, (sum, d) => sum + d.duration.inMinutes);
  return Duration(minutes: (totalMinutes / week.length).round());
}

bool _isWeekend(DateTime d) =>
    d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

/// Result of the custom "weekday vs weekend" insight.
class WeekdayWeekend {
  /// False when there aren't both weekday and weekend samples to compare.
  final bool hasEnoughData;

  /// Average steps on Mon–Fri days.
  final double weekdayAverage;

  /// Average steps on Sat–Sun days.
  final double weekendAverage;

  const WeekdayWeekend({
    required this.hasEnoughData,
    required this.weekdayAverage,
    required this.weekendAverage,
  });

  /// True when weekdays have the higher (or equal) average step count.
  bool get weekdaysHigher => weekdayAverage >= weekendAverage;
}

/// Custom insight: do you move more on weekdays or weekends? Compares the average
/// of Mon–Fri to Sat–Sun; needs both groups present and some movement to compare.
WeekdayWeekend weekdayVsWeekend(List<DailySteps> week) {
  final weekdays = week.where((d) => !_isWeekend(d.day)).toList();
  final weekends = week.where((d) => _isWeekend(d.day)).toList();
  final weekdayAvg = averageSteps(weekdays);
  final weekendAvg = averageSteps(weekends);

  return WeekdayWeekend(
    hasEnoughData: weekdays.isNotEmpty &&
        weekends.isNotEmpty &&
        (weekdayAvg > 0 || weekendAvg > 0),
    weekdayAverage: weekdayAvg,
    weekendAverage: weekendAvg,
  );
}

/// Secondary insight: the weekday (1 = Mon … 7 = Sun) with the highest average
/// steps. Returns null when there's no positive data to rank.
int? mostActiveWeekday(List<DailySteps> week) {
  if (week.isEmpty) return null;
  final totals = <int, int>{};
  final counts = <int, int>{};
  for (final d in week) {
    totals[d.day.weekday] = (totals[d.day.weekday] ?? 0) + d.steps;
    counts[d.day.weekday] = (counts[d.day.weekday] ?? 0) + 1;
  }
  int? best;
  double bestAvg = -1;
  for (final weekday in totals.keys) {
    final avg = totals[weekday]! / counts[weekday]!;
    if (avg > bestAvg) {
      bestAvg = avg;
      best = weekday;
    }
  }
  return bestAvg > 0 ? best : null;
}
