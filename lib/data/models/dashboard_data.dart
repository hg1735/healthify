/// Data backing the Dashboard screen: today's steps and today's sleep.
///
/// [steps] and [sleep] are null when there's no real data to show — the screen
/// renders an empty state rather than substituting a value. In sample-preview
/// mode they're always populated and [isSample] is true.
class DashboardData {
  /// Today's step total, or null when nothing was recorded yet.
  final int? steps;

  /// Today's sleep, or null when nothing was recorded.
  final Duration? sleep;

  /// True when this is sample-preview data, not real Health Connect data.
  final bool isSample;

  const DashboardData({
    this.steps,
    this.sleep,
    this.isSample = false,
  });

  bool get hasSteps => steps != null;
}
