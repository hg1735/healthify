import 'package:intl/intl.dart';

final NumberFormat _stepFormat = NumberFormat.decimalPattern();

/// "7432" -> "7,432".
String formatSteps(num steps) => _stepFormat.format(steps.round());

/// Duration -> "7h 18m" (or "18m" when under an hour).
String formatDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  if (hours == 0) return '${minutes}m';
  return '${hours}h ${minutes}m';
}
