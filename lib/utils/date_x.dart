/// Local midnight for [d] — the canonical "day" key used across the app.
DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Single-letter label for weekday 1..7 (Mon..Sun), for chart axes.
String weekdayLetter(int weekday) => _letters[(weekday - 1) % 7];

const _names = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Full weekday name for weekday 1..7 (Mon..Sun).
String weekdayName(int weekday) => _names[(weekday - 1) % 7];
