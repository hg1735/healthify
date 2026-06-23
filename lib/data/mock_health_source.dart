import '../utils/date_x.dart';
import 'models/daily_sleep.dart';
import 'models/daily_steps.dart';

/// Deterministic sample data for the "Preview with sample data" mode.
/// Whatever this returns is always labeled "Sample data" in the UI.
class MockHealthSource {
  int todaySteps() => 2450;

  Duration todaySleep() => const Duration(minutes: 488);

  // Weekday-heavy so the weekday-vs-weekend insight is meaningful in a demo.
  static const _stepsByWeekday = <int, int>{
    DateTime.monday: 9800,
    DateTime.tuesday: 11200,
    DateTime.wednesday: 2450,
    DateTime.thursday: 10100,
    DateTime.friday: 9300,
    DateTime.saturday: 6100,
    DateTime.sunday: 5400,
  };

  List<DailySteps> weeklySteps() {
    final today = startOfDay(DateTime.now());
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return DailySteps(day: day, steps: _stepsByWeekday[day.weekday]!);
    });
  }

  List<DailySleep> weeklySleep() {
    final today = startOfDay(DateTime.now());
    const minutes = [402, 433, 451, 388, 470, 505, 488]; // ~6.5–8.4h
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return DailySleep(day: day, duration: Duration(minutes: minutes[i]));
    });
  }
}
