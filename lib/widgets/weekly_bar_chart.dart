import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../utils/date_x.dart';

/// Rounds [values]'s max up to a clean ceiling so bars don't touch the top.
double niceMax(List<double> values, double step) {
  final maxValue = values.fold<double>(0, math.max);
  if (maxValue <= 0) return step;
  return (maxValue / step).ceil() * step;
}

/// A minimal 7-day bar chart. Today's bar is full accent; the rest are dimmed.
/// API verified against fl_chart 1.2.0.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.values,
    required this.weekdays,
    required this.accent,
    required this.maxY,
    required this.semanticsLabel,
    this.todayIndex,
  });

  /// 7 values, oldest → newest.
  final List<double> values;

  /// Weekday number (1–7) for each value, same order/length as [values].
  final List<int> weekdays;
  final Color accent;
  final double maxY;
  final String semanticsLabel;
  final int? todayIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY,
            borderData: FlBorderData(show: false),
            gridData: const FlGridData(show: false),
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= weekdays.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: Insets.sm),
                      child: Text(
                        weekdayLetter(weekdays[i]),
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < values.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: values[i],
                      width: 16,
                      borderRadius: BorderRadius.circular(6),
                      color: i == todayIndex
                          ? accent
                          : accent.withValues(alpha: 0.35),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
