import '../insights/insights_data.dart';
import 'health_connect_source.dart';
import 'models/dashboard_data.dart';
import 'models/permission_status.dart';

abstract interface class HealthRepository {
  Future<HealthAvailability> availability();
  Future<void> installHealthConnect();
  Future<bool> requestPermissions();

  /// Whether access is already granted. `null` means "can't tell" (Health
  /// Connect hides granted READ state on Android) — not "denied".
  Future<bool?> hasPermissions();

  /// Opens Health Connect's settings so the user can grant access manually
  /// (the recovery path once HC has locked its in-app dialog). Returns whether
  /// a settings screen actually opened.
  Future<bool> openHealthConnectSettings();
  Future<DashboardData> loadDashboard();
  Future<InsightsData> loadInsights();
}

/// Reads only from Health Connect; missing data/errors surface as empty state or error.
/// Sample data is handled by the providers, not here.
class HealthConnectRepository implements HealthRepository {
  final HealthConnectSource _hc = HealthConnectSource();

  @override
  Future<HealthAvailability> availability() => _hc.availability();

  @override
  Future<void> installHealthConnect() => _hc.installHealthConnect();

  @override
  Future<bool> requestPermissions() => _hc.requestPermissions();

  @override
  Future<bool?> hasPermissions() => _hc.hasPermissions();

  @override
  Future<bool> openHealthConnectSettings() => _hc.openHealthConnectSettings();

  @override
  Future<DashboardData> loadDashboard() async {
    // Single, fast read. Null steps/sleep surface as the empty state instantly;
    // a cold-start empty is healed by a background re-read (see MainShell), so
    // we never block here waiting on data that may genuinely not exist.
    final steps = await _hc.todaySteps();
    final sleep = await _hc.todaySleep();
    return DashboardData(steps: steps, sleep: sleep);
  }

  @override
  Future<InsightsData> loadInsights() async {
    // Weekly series (missing days = 0); all-zeros shows empty state, not zero charts.
    final steps = await _hc.weeklySteps();
    final sleep = await _hc.weeklySleep();
    return InsightsData.compute(weekSteps: steps, weekSleep: sleep, isSample: false);
  }
}
