/// Sleep recorded for a single night, attributed to the morning it ended on.
///
/// Pure data: no Flutter imports.
class DailySleep {
  /// Local midnight of the day this night's sleep is attributed to.
  final DateTime day;

  /// Total sleep duration for the night.
  final Duration duration;

  const DailySleep({required this.day, required this.duration});

  @override
  String toString() => 'DailySleep($day, ${duration.inMinutes}m)';
}
