import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../insights/insights_data.dart';
import '../../providers/health_providers.dart';
import '../../theme/tokens.dart';
import '../../utils/date_x.dart';
import '../../utils/formatters.dart';
import '../../widgets/data_source_toggle.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/loading.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/sample_chip.dart';
import '../../widgets/section_header.dart';
import '../../widgets/weekly_bar_chart.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(insightsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: const [DataSourceToggle(), SizedBox(width: Insets.sm)],
      ),
      body: async.when(
        // Keep showing the current result during a background cold-start
        // re-read (see MainShell) instead of flashing the skeleton.
        skipLoadingOnReload: true,
        loading: () => const InsightsSkeleton(),
        error: (error, _) => ErrorView(
          message: 'Something went wrong building your insights.',
          onRetry: () => ref.invalidate(insightsProvider),
        ),
        data: (data) => data.hasData
            ? _InsightsBody(
                data: data,
                onRefresh: () async => ref.invalidate(insightsProvider),
              )
            : const EmptyView(
                icon: Icons.insights_outlined,
                title: 'No activity yet',
                message:
                    'Once Health Connect has your steps and sleep, your weekly '
                    'averages and insights will appear here.',
              ),
      ),
    );
  }
}

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({required this.data, required this.onRefresh});

  final InsightsData data;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final stepValues = data.weekSteps.map((d) => d.steps.toDouble()).toList();
    final sleepHours =
        data.weekSleep.map((d) => d.duration.inMinutes / 60).toList();
    final stepWeekdays = data.weekSteps.map((d) => d.day.weekday).toList();
    final sleepWeekdays = data.weekSleep.map((d) => d.day.weekday).toList();
    final todayIndex = data.weekSteps.length - 1; // series ends today

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(Insets.md),
        children: [
          SectionHeader(
            '7-day averages',
            trailing: data.isSample ? const SampleChip() : null,
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: MetricCard(
                    icon: Icons.directions_walk,
                    accent: MetricColors.steps,
                    label: 'Avg steps',
                    value: formatSteps(data.averageSteps),
                    suffix: '/day',
                  ),
                ),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: MetricCard(
                    icon: Icons.bedtime_outlined,
                    accent: MetricColors.sleep,
                    label: 'Avg sleep',
                    value: formatDuration(data.averageSleep),
                    suffix: '/night',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Insets.lg),

          SectionHeader('Your insight'),
          InsightCard(
            icon: Icons.insights_outlined,
            accent: MetricColors.steps,
            category: 'Weekdays vs weekends',
            child: _weekdayWeekendText(context, data),
          ),
          if (data.mostActiveWeekday != null) ...[
            const SizedBox(height: Insets.md),
            InsightCard(
              icon: Icons.local_fire_department_outlined,
              accent: MetricColors.caution,
              category: 'Most active day',
              child: Text(
                'Your most active day is ${weekdayName(data.mostActiveWeekday!)}.',
              ),
            ),
          ],
          const SizedBox(height: Insets.lg),

          SectionHeader('Steps this week'),
          WeeklyBarChart(
            values: stepValues,
            weekdays: stepWeekdays,
            accent: MetricColors.steps,
            maxY: niceMax(stepValues, 2000),
            todayIndex: todayIndex,
            semanticsLabel: _seriesLabel('Steps', stepWeekdays,
                stepValues.map((v) => v.round().toString()).toList()),
          ),
          const SizedBox(height: Insets.lg),

          SectionHeader('Sleep this week'),
          WeeklyBarChart(
            values: sleepHours,
            weekdays: sleepWeekdays,
            accent: MetricColors.sleep,
            maxY: niceMax(sleepHours, 2),
            todayIndex: todayIndex,
            semanticsLabel: _seriesLabel('Sleep', sleepWeekdays,
                sleepHours.map((v) => '${v.toStringAsFixed(1)}h').toList()),
          ),
        ],
      ),
    );
  }

  Widget _weekdayWeekendText(BuildContext context, InsightsData data) {
    final insight = data.weekdayInsight;
    if (!insight.hasEnoughData) {
      return const Text(
        'Not enough weekday and weekend data yet to compare your activity.',
      );
    }
    // Higher average in green, lower in amber.
    final weekdaysHigher = insight.weekdaysHigher;
    final weekdayStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: weekdaysHigher ? MetricColors.positive : MetricColors.caution,
    );
    final weekendStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: weekdaysHigher ? MetricColors.caution : MetricColors.positive,
    );
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Your average steps are '),
          TextSpan(text: formatSteps(insight.weekdayAverage), style: weekdayStyle),
          const TextSpan(text: ' on weekdays vs '),
          TextSpan(text: formatSteps(insight.weekendAverage), style: weekendStyle),
          const TextSpan(text: ' on weekends.'),
        ],
      ),
    );
  }

  String _seriesLabel(String metric, List<int> weekdays, List<String> values) {
    final parts = [
      for (var i = 0; i < weekdays.length; i++)
        '${weekdayName(weekdays[i])} ${values[i]}',
    ];
    return '$metric over 7 days. ${parts.join(', ')}.';
  }
}
