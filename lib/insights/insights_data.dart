import '../data/models/daily_sleep.dart';
import '../data/models/daily_steps.dart';
import 'insight_engine.dart' as engine;

/// Everything the Insights screen needs, assembled from the 7-day series.
class InsightsData {
  final double averageSteps;
  final Duration averageSleep;
  final List<DailySteps> weekSteps;
  final List<DailySleep> weekSleep;
  final engine.WeekdayWeekend weekdayInsight;

  /// Weekday (1–7) with the highest average steps, or null.
  final int? mostActiveWeekday;

  /// True when any part of this data is mock/sample (device had no real data).
  final bool isSample;

  const InsightsData({
    required this.averageSteps,
    required this.averageSleep,
    required this.weekSteps,
    required this.weekSleep,
    required this.weekdayInsight,
    required this.mostActiveWeekday,
    required this.isSample,
  });

  /// True when the week has at least one non-zero day of steps or sleep.
  /// When false (and not sample), the screen shows an empty state.
  bool get hasData =>
      weekSteps.any((d) => d.steps > 0) ||
      weekSleep.any((d) => d.duration > Duration.zero);

  /// Builds the aggregate by running the pure engine over the series.
  factory InsightsData.compute({
    required List<DailySteps> weekSteps,
    required List<DailySleep> weekSleep,
    required bool isSample,
  }) {
    return InsightsData(
      averageSteps: engine.averageSteps(weekSteps),
      averageSleep: engine.averageSleep(weekSleep),
      weekSteps: weekSteps,
      weekSleep: weekSleep,
      weekdayInsight: engine.weekdayVsWeekend(weekSteps),
      mostActiveWeekday: engine.mostActiveWeekday(weekSteps),
      isSample: isSample,
    );
  }
}
