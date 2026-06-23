import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/permission_status.dart';
import '../../providers/health_providers.dart';
import '../../widgets/error_view.dart';
import '../dashboard/dashboard_screen.dart';
import '../insights/insights_screen.dart';
import '../permission/permission_screens.dart';

/// Decides what to show: the permission gate, or the main app once we're "in"
/// (either granted, or the user chose to preview with sample data).
///
/// Stateful so it can re-check access on app resume — covers the user revoking
/// permission in system settings while we were backgrounded.
class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionControllerProvider.notifier).revalidate();
      // Returning from the Health Connect permission UI (or any background) is a
      // resume; re-read so freshly-granted data shows without a manual toggle.
      // No-op while on a gate screen (no listeners) or in sample mode.
      if (!ref.read(sampleModeProvider)) {
        ref.invalidate(dashboardProvider);
        ref.invalidate(insightsProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(sampleModeProvider)) return const MainShell();

    final permission = ref.watch(permissionControllerProvider);
    return permission.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: ErrorView(
          message: 'Could not check Health Connect.',
          onRetry: ref.read(permissionControllerProvider.notifier).recheck,
        ),
      ),
      data: (state) => switch (state) {
        PermissionGranted() => const MainShell(),
        PermissionUnknown() => const WelcomeScreen(),
        PermissionDenied() => const DeniedScreen(),
        HealthConnectUnavailable(:final canInstall) =>
          UnavailableScreen(canInstall: canInstall),
      },
    );
  }
}

/// Bottom-nav shell hosting the two required screens.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;
  final _coldStartTimers = <Timer>[];

  static const _pages = [DashboardScreen(), InsightsScreen()];

  @override
  void initState() {
    super.initState();
    _scheduleColdStartHeal();
  }

  /// Health Connect can answer the first read after a grant or a cold start
  /// (e.g. a just-launched emulator) before it's ready, returning empty. We show
  /// that empty result immediately (no blocking), then re-read a few times in
  /// the background so real data fills in on its own — without a manual toggle.
  /// Each re-read is a single fast query and only runs *while still empty*, so
  /// an account that genuinely has no data is never delayed.
  void _scheduleColdStartHeal() {
    if (ref.read(sampleModeProvider)) return;
    for (final delay in const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
    ]) {
      _coldStartTimers.add(Timer(delay, _refreshWhileEmpty));
    }
  }

  void _refreshWhileEmpty() {
    if (!mounted || ref.read(sampleModeProvider)) return;
    final dash = ref.read(dashboardProvider).asData?.value;
    if (dash == null || (dash.steps == null && dash.sleep == null)) {
      ref.invalidate(dashboardProvider);
    }
    final insights = ref.read(insightsProvider).asData?.value;
    if (insights == null || !insights.hasData) {
      ref.invalidate(insightsProvider);
    }
  }

  @override
  void dispose() {
    for (final t in _coldStartTimers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
