import 'dart:io' show Platform;

import 'package:flutter/services.dart'
    show MethodChannel, MissingPluginException, PlatformException;
import 'package:health/health.dart';

import '../utils/date_x.dart';
import 'models/daily_sleep.dart';
import 'models/daily_steps.dart';
import 'models/permission_status.dart';

/// ONLY place that touches the health SDK; everything else uses the repository interface.
class HealthConnectSource {
  final Health _health = Health();

  /// Bridges to native intent for HC settings (recovery when in-app dialog locks).
  static const _platform = MethodChannel('healthify/health_connect');

  /// Configure lazily once; every method awaits it so ordering is safe.
  late final Future<void> _configured = _health.configure();

  static const _readTypes = [HealthDataType.STEPS, HealthDataType.SLEEP_SESSION];
  List<HealthDataAccess> get _readPermissions =>
      _readTypes.map((_) => HealthDataAccess.READ).toList();

  Future<HealthAvailability> availability() async {
    if (!Platform.isAndroid) return HealthAvailability.unsupported;
    await _configured;
    final status = await _health.getHealthConnectSdkStatus();
    if (status == null) return HealthAvailability.unsupported;
    return status == HealthConnectSdkStatus.sdkAvailable
        ? HealthAvailability.available
        : HealthAvailability.needsInstall;
  }

  Future<void> installHealthConnect() async {
    await _configured;
    await _health.installHealthConnect();
  }

  Future<bool> requestPermissions() async {
    await _configured;
    // Read gates on health.READ_* only; ACTIVITY_RECOGNITION not needed (read-only).
    return _health.requestAuthorization(_readTypes, permissions: _readPermissions);
  }

  /// Best-effort check of whether access is already granted. Returns `null`
  /// when Health Connect won't disclose it (common on Android for READ), so
  /// callers must treat null as "unknown", not "denied".
  Future<bool?> hasPermissions() async {
    await _configured;
    return _health.hasPermissions(_readTypes, permissions: _readPermissions);
  }

  /// Opens HC settings. Returns whether the screen actually opened.
  Future<bool> openHealthConnectSettings() async {
    try {
      final opened =
          await _platform.invokeMethod<bool>('openHealthConnectSettings');
      return opened ?? false;
    } on MissingPluginException {
      return false; // native handler not registered (needs a full rebuild)
    } on PlatformException {
      return false;
    }
  }

  /// Today's step total (local midnight → now). Null when there's no data.
  /// Today is capped at the current time; the weekly series uses the same
  /// `[midnight, now]` window for today so the dashboard and Insights agree.
  Future<int?> todaySteps() async {
    await _configured;
    final now = DateTime.now();
    return _health.getTotalStepsInInterval(
      startOfDay(now),
      now,
      includeManualEntry: true,
    );
  }

  /// Today's total sleep (local midnight → now). Null when nothing was
  /// recorded. Today is capped at the current time, matching the weekly
  /// series' today bucket so the dashboard and Insights stay consistent.
  Future<Duration?> todaySleep() async {
    await _configured;
    final now = DateTime.now();
    final slept = await _sleepBetween(startOfDay(now), now);
    return slept == Duration.zero ? null : slept;
  }

  /// 7 days of steps, oldest → newest, always length 7 (missing days = 0).
  /// Past days span the whole calendar day; today is capped at `now`.
  Future<List<DailySteps>> weeklySteps() async {
    await _configured;
    final now = DateTime.now();
    final today = startOfDay(now);
    final result = <DailySteps>[];
    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final end = i == 0 ? now : day.add(const Duration(days: 1));
      final steps =
          await _health.getTotalStepsInInterval(day, end, includeManualEntry: true);
      result.add(DailySteps(day: day, steps: steps ?? 0));
    }
    return result;
  }

  /// 7 days of sleep, oldest → newest, always length 7.
  /// Past days span the whole calendar day; today is capped at `now`.
  Future<List<DailySleep>> weeklySleep() async {
    await _configured;
    final now = DateTime.now();
    final today = startOfDay(now);
    final result = <DailySleep>[];
    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final end = i == 0 ? now : day.add(const Duration(days: 1));
      result.add(DailySleep(day: day, duration: await _sleepBetween(day, end)));
    }
    return result;
  }

  /// Sums sleep in a window. Prefers SLEEP_SESSION (total session); falls back
  /// to summing asleep stages so we don't double-count. Sleep points' duration
  /// is `dateTo - dateFrom` (the package stores sleep value as minutes).
  Future<Duration> _sleepBetween(DateTime start, DateTime end) async {
    Duration total(List<HealthDataPoint> points) =>
        points.fold(Duration.zero, (acc, p) => acc + p.dateTo.difference(p.dateFrom));

    final sessions = _health.removeDuplicates(await _health.getHealthDataFromTypes(
      types: const [HealthDataType.SLEEP_SESSION],
      startTime: start,
      endTime: end,
    ));
    if (sessions.isNotEmpty) return total(sessions);

    final stages = _health.removeDuplicates(await _health.getHealthDataFromTypes(
      types: const [
        HealthDataType.SLEEP_ASLEEP,
        HealthDataType.SLEEP_DEEP,
        HealthDataType.SLEEP_LIGHT,
        HealthDataType.SLEEP_REM,
      ],
      startTime: start,
      endTime: end,
    ));
    return total(stages);
  }
}
