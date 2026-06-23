import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/health_repository.dart';
import '../data/models/dashboard_data.dart';
import '../data/onboarding_store.dart';
import '../data/sample_data.dart';
import '../insights/insights_data.dart';

export 'permission_controller.dart';

/// The repository. Override this in tests with a fake.
final healthRepositoryProvider =
    Provider<HealthRepository>((ref) => HealthConnectRepository());

/// Persisted onboarding state (overridden in main/tests); throws if not set.
final onboardingStoreProvider = Provider<OnboardingStore>(
    (ref) => throw UnimplementedError('onboardingStoreProvider not overridden'));

class SampleMode extends Notifier<bool> {
  @override
  bool build() => false;
  void enable() => state = true;
  void toggle() => state = !state;
}

final sampleModeProvider = NotifierProvider<SampleMode, bool>(SampleMode.new);

/// Sample data when toggled, otherwise real HC data (empty state when missing).
final dashboardProvider = FutureProvider<DashboardData>((ref) {
  if (ref.watch(sampleModeProvider)) return SampleData().dashboard();
  return ref.watch(healthRepositoryProvider).loadDashboard();
});

/// Sample data when toggled, otherwise real HC data (empty state when no data).
final insightsProvider = FutureProvider<InsightsData>((ref) {
  if (ref.watch(sampleModeProvider)) return SampleData().insights();
  return ref.watch(healthRepositoryProvider).loadInsights();
});
