/// Steps recorded on a single calendar day.
///
/// Pure data: no Flutter imports, so it can be used by the unit-tested
/// [insight engine] without pulling in the framework.
class DailySteps {
  /// Local midnight for the day these steps belong to.
  final DateTime day;

  /// Total steps for [day]. Never negative.
  final int steps;

  const DailySteps({required this.day, required this.steps});

  @override
  String toString() => 'DailySteps($day, $steps)';
}
