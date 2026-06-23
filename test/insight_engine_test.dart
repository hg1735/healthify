import 'package:flutter_test/flutter_test.dart';
import 'package:healthify/data/models/daily_sleep.dart';
import 'package:healthify/data/models/daily_steps.dart';
import 'package:healthify/insights/insight_engine.dart';

// A 7-day window starting Mon 2026-06-15 (weekday/weekend derived from the date,
// so assertions hold regardless of the calendar).
final _days = List.generate(7, (i) => DateTime(2026, 6, 15).add(Duration(days: i)));
bool _isWeekend(DateTime d) =>
    d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

void main() {
  group('averageSteps', () {
    test('mean of the series', () {
      final week = [
        DailySteps(day: _days[0], steps: 1000),
        DailySteps(day: _days[1], steps: 3000),
      ];
      expect(averageSteps(week), 2000);
    });

    test('empty series is 0', () => expect(averageSteps([]), 0));
  });

  group('averageSleep', () {
    test('mean rounded to minutes', () {
      final week = [
        DailySleep(day: _days[0], duration: const Duration(hours: 8)),
        DailySleep(day: _days[1], duration: const Duration(hours: 7)),
      ];
      expect(averageSleep(week), const Duration(minutes: 450)); // 7h30m
    });

    test('empty series is zero', () => expect(averageSleep([]), Duration.zero));
  });

  group('weekdayVsWeekend', () {
    test('reports weekday and weekend averages, weekdays higher', () {
      final week = _days
          .map((d) => DailySteps(day: d, steps: _isWeekend(d) ? 5000 : 10000))
          .toList();
      final r = weekdayVsWeekend(week);
      expect(r.hasEnoughData, isTrue);
      expect(r.weekdaysHigher, isTrue);
      expect(r.weekdayAverage, 10000);
      expect(r.weekendAverage, 5000);
    });

    test('reports weekends higher when they are', () {
      final week = _days
          .map((d) => DailySteps(day: d, steps: _isWeekend(d) ? 12000 : 6000))
          .toList();
      final r = weekdayVsWeekend(week);
      expect(r.weekdaysHigher, isFalse);
      expect(r.weekdayAverage, 6000);
      expect(r.weekendAverage, 12000);
    });

    test('no weekend data → not enough data, no divide by zero', () {
      final weekdaysOnly =
          _days.where((d) => !_isWeekend(d)).map((d) => DailySteps(day: d, steps: 8000)).toList();
      expect(weekdayVsWeekend(weekdaysOnly).hasEnoughData, isFalse);
    });

    test('zero weekend baseline → still enough data, weekend average 0', () {
      final week = _days
          .map((d) => DailySteps(day: d, steps: _isWeekend(d) ? 0 : 9000))
          .toList();
      final r = weekdayVsWeekend(week);
      expect(r.hasEnoughData, isTrue);
      expect(r.weekdaysHigher, isTrue);
      expect(r.weekdayAverage, 9000);
      expect(r.weekendAverage, 0);
    });

    test('all zero → not enough data', () {
      final week = _days.map((d) => DailySteps(day: d, steps: 0)).toList();
      expect(weekdayVsWeekend(week).hasEnoughData, isFalse);
    });
  });

  group('mostActiveWeekday', () {
    test('picks the day with the highest average', () {
      final week = _days
          .map((d) => DailySteps(day: d, steps: d.weekday == DateTime.wednesday ? 20000 : 5000))
          .toList();
      expect(mostActiveWeekday(week), DateTime.wednesday);
    });

    test('all zero → null', () {
      final week = _days.map((d) => DailySteps(day: d, steps: 0)).toList();
      expect(mostActiveWeekday(week), isNull);
    });

    test('empty → null', () => expect(mostActiveWeekday([]), isNull));
  });
}
