import 'package:flutter/material.dart';
import 'package:health/health.dart';

/// DEV-ONLY tool — NOT part of the app. Seeds 7 days of sample steps + sleep
/// into Health Connect via the write APIs so the read-only app shows real data
/// on an emulator that has none.
///
/// Run it on a connected device/emulator:
///   flutter run -t lib/dev/seed_health_connect.dart
/// then tap "Grant & seed" and approve the Health Connect write permissions.
/// Requires the (dev-only) WRITE_STEPS / WRITE_SLEEP entries in AndroidManifest.
void main() => runApp(const _SeederApp());

const _types = [HealthDataType.STEPS, HealthDataType.SLEEP_SESSION];

class _SeederApp extends StatelessWidget {
  const _SeederApp();
  @override
  Widget build(BuildContext context) => const MaterialApp(home: _SeederScreen());
}

class _SeederScreen extends StatefulWidget {
  const _SeederScreen();
  @override
  State<_SeederScreen> createState() => _SeederScreenState();
}

class _SeederScreenState extends State<_SeederScreen> {
  final _health = Health();
  String _status = 'Tap to grant write access and seed 7 days of data.';
  bool _busy = false;

  Future<void> _seed() async {
    setState(() {
      _busy = true;
      _status = 'Configuring Health Connect…';
    });
    try {
      await _health.configure();
      final granted = await _health.requestAuthorization(
        _types,
        permissions: _types.map((_) => HealthDataAccess.READ_WRITE).toList(),
      );
      if (!granted) {
        setState(() {
          _status = 'Write permission was not granted.';
          _busy = false;
        });
        return;
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      var written = 0;

      // Clear first: wipe a generous window so re-running is idempotent and any
      // duplicate records from earlier runs are removed. Health Connect keeps
      // every written record, and `pm clear` doesn't touch its system-module
      // store, so deleting via the SDK (needs WRITE) is the reliable reset.
      setState(() => _status = 'Clearing previous data…');
      final wipeStart = today.subtract(const Duration(days: 30));
      final wipeEnd = now.add(const Duration(days: 1));
      for (final type in _types) {
        await _health.delete(type: type, startTime: wipeStart, endTime: wipeEnd);
      }

      // The app reads each day as [midnight, nextMidnight] EXCEPT today, which
      // is capped at [midnight, now]. So we seed a full day's total for past
      // days and a partial, time-of-day-scaled total for today, and keep each
      // night's sleep inside one calendar day so per-day reads never
      // double-count a session that crosses midnight.
      //
      // Day 0 = today, back through 6 days ago (one full week).
      for (var i = 0; i < 7; i++) {
        final day = today.subtract(Duration(days: i));
        final isToday = i == 0;
        final isWeekend =
            day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;

        // Steps: one record across the active part of the day (08:00–22:00).
        // For today, stop at `now` and scale the count to the fraction of the
        // active window elapsed, so "today so far" looks realistic.
        final fullDaySteps = (isWeekend ? 5200 : 9100) + (i * 137) % 4200;
        final activeStart = day.add(const Duration(hours: 0));
        final activeEnd = day.add(const Duration(hours: 22));
        final stepEnd =
            isToday && now.isBefore(activeEnd) ? now : activeEnd;
        if (activeStart.isBefore(stepEnd)) {
          final fraction = isToday
              ? (stepEnd.difference(activeStart).inMinutes /
                      activeEnd.difference(activeStart).inMinutes)
                  .clamp(0.0, 1.0)
              : 1.0;
          final steps = (fullDaySteps * fraction).round();
          if (steps > 0) {
            await _health.writeHealthData(
              value: steps.toDouble(),
              type: HealthDataType.STEPS,
              startTime: activeStart,
              endTime: stepEnd,
              recordingMethod: RecordingMethod.manual,
            );
          }
        }

        // Sleep: a 6.5–8.5h session that starts at 00:30 and ends in the
        // morning, fully inside this calendar day (so it's attributed to one
        // day only). For today it ends well before `now`.
        final sleepMins = 390 + (i * 23) % 120;
        final sleepStart = day.add(const Duration(minutes: 30));
        await _health.writeHealthData(
          value: sleepMins.toDouble(),
          type: HealthDataType.SLEEP_SESSION,
          startTime: sleepStart,
          endTime: sleepStart.add(Duration(minutes: sleepMins)),
          recordingMethod: RecordingMethod.manual,
        );

        written++;
        setState(() => _status = 'Seeding… $written / 7 days');
      }

      setState(() => _status =
          'Done — seeded $written days of steps + sleep.\n\nNow run the main '
          'app (flutter run) and grant read access to see it.');
    } catch (e) {
      setState(() => _status = 'Error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seed Health Connect (dev)')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_busy) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
              ],
              Text(_status, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _seed,
                child: const Text('Grant & seed 7 days'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
