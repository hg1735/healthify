import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/dashboard_data.dart';
import '../../providers/health_providers.dart';
import '../../theme/tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/data_source_toggle.dart';
import '../../widgets/error_view.dart';
import '../../widgets/icon_chip.dart';
import '../../widgets/loading.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/sample_chip.dart';
import '../../widgets/step_ring.dart';

const int _stepGoal = 10000;

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: const [DataSourceToggle(), SizedBox(width: Insets.sm)],
      ),
      body: async.when(
        // Keep showing the current result during a background cold-start
        // re-read (see MainShell) instead of flashing the skeleton.
        skipLoadingOnReload: true,
        loading: () => const DashboardSkeleton(),
        error: (error, _) => ErrorView(
          message: 'Something went wrong reading your health data.',
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (data) => _DashboardBody(
          data: data,
          onRefresh: () async => ref.invalidate(dashboardProvider),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.data, required this.onRefresh});

  final DashboardData data;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(Insets.md),
        children: [
          Text(
            DateFormat('EEEE, d MMMM').format(DateTime.now()),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: Insets.md),
          _StepHeroCard(data: data),
          const SizedBox(height: Insets.md),
          _SleepCard(data: data),
        ],
      ),
    );
  }
}

class _StepHeroCard extends StatelessWidget {
  const _StepHeroCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: Insets.xl,
          horizontal: Insets.lg,
        ),
        child: data.hasSteps
            // Ring centered; walking icon left-aligned (matches sleep layout).
            ? Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StepRing(steps: data.steps!, goal: _stepGoal),
                        const SizedBox(height: Insets.md),
                        Text(
                          'of ${formatSteps(_stepGoal)} steps goal',
                          style: text.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        if (data.isSample) ...[
                          const SizedBox(height: Insets.sm),
                          const SampleChip(),
                        ],
                      ],
                    ),
                  ),
                  const Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconChip(
                        icon: Icons.directions_walk,
                        accent: MetricColors.steps,
                      ),
                    ),
                  ),
                ],
              )
            : _EmptyMetric(
                icon: Icons.directions_walk,
                title: 'No steps recorded yet today',
              ),
      ),
    );
  }
}

class _SleepCard extends StatelessWidget {
  const _SleepCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final sleep = data.sleep;
    final formatted = sleep == null ? 'No data' : formatDuration(sleep);
    return MetricCard(
      icon: Icons.bedtime_outlined,
      accent: MetricColors.sleep,
      label: 'Sleep today',
      value: formatted,
      iconLeading: true,
      semanticsValue: 'Sleep today: ${sleep == null ? 'no data' : formatted}',
      footer: data.isSample && sleep != null
          ? const Align(alignment: Alignment.center, child: SampleChip())
          : null,
    );
  }
}

class _EmptyMetric extends StatelessWidget {
  const _EmptyMetric({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(icon, size: 40, color: scheme.onSurfaceVariant),
        const SizedBox(height: Insets.md),
        Text(
          title,
          style: text.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
