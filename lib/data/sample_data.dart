import '../insights/insights_data.dart';
import 'mock_health_source.dart';
import 'models/dashboard_data.dart';

/// Builds the data shown in "Preview with sample data" mode from the
/// deterministic [MockHealthSource]. Centralized here so the dashboard and
/// insights previews always stay in sync (and are easy to swap out).
class SampleData {
  SampleData([MockHealthSource? source]) : _mock = source ?? MockHealthSource();

  final MockHealthSource _mock;

  DashboardData dashboard() => DashboardData(
        steps: _mock.todaySteps(),
        sleep: _mock.todaySleep(),
        isSample: true,
      );

  InsightsData insights() => InsightsData.compute(
        weekSteps: _mock.weeklySteps(),
        weekSleep: _mock.weeklySleep(),
        isSample: true,
      );
}
