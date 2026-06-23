import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthify/data/health_repository.dart';
import 'package:healthify/data/mock_health_source.dart';
import 'package:healthify/data/models/dashboard_data.dart';
import 'package:healthify/data/models/permission_status.dart';
import 'package:healthify/features/dashboard/dashboard_screen.dart';
import 'package:healthify/features/insights/insights_screen.dart';
import 'package:healthify/insights/insights_data.dart';
import 'package:healthify/providers/health_providers.dart';
import 'package:healthify/widgets/data_source_toggle.dart';
import 'package:healthify/widgets/loading.dart';
import 'package:healthify/widgets/sample_chip.dart';

/// Hand-written fake — no Health Connect, so widget tests run on a laptop.
class FakeHealthRepository implements HealthRepository {
  FakeHealthRepository({this.dashboard, this.insights, this.delay = Duration.zero});

  final DashboardData? dashboard;
  final InsightsData? insights;
  final Duration delay;

  @override
  Future<HealthAvailability> availability() async => HealthAvailability.available;
  @override
  Future<void> installHealthConnect() async {}
  @override
  Future<bool> requestPermissions() async => true;
  @override
  Future<bool?> hasPermissions() async => true;
  @override
  Future<bool> openHealthConnectSettings() async => true;

  @override
  Future<DashboardData> loadDashboard() => Future.delayed(
        delay,
        () => dashboard ?? const DashboardData(steps: 0, sleep: Duration.zero),
      );

  @override
  Future<InsightsData> loadInsights() => Future.delayed(
        delay,
        () =>
            insights ??
            InsightsData.compute(weekSteps: const [], weekSleep: const [], isSample: false),
      );
}

Widget _wrap(Widget child, HealthRepository repo, {double textScale = 1.0}) =>
    ProviderScope(
      overrides: [healthRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        builder: (context, body) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: body!,
        ),
        home: child,
      ),
    );

void main() {
  testWidgets('dashboard shows a skeleton while loading', (tester) async {
    await tester.pumpWidget(
      _wrap(const DashboardScreen(),
          FakeHealthRepository(delay: const Duration(seconds: 1))),
    );
    await tester.pump(); // first frame: still loading
    expect(find.byType(DashboardSkeleton), findsOneWidget);

    await tester.pump(const Duration(seconds: 1)); // let the future resolve
    await tester.pump(const Duration(milliseconds: 800)); // settle animations
  });

  testWidgets('dashboard shows steps, sleep, and the sample chip', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DashboardScreen(),
        FakeHealthRepository(
          dashboard: const DashboardData(
            steps: 8240,
            sleep: Duration(hours: 7, minutes: 18),
            isSample: true,
          ),
        ),
      ),
    );
    await tester.pump(); // start the future
    await tester.pump(const Duration(milliseconds: 800)); // resolve + rebuild
    await tester.pump(const Duration(milliseconds: 800)); // settle the ring

    expect(find.text('8,240'), findsOneWidget);
    expect(find.text('7h 18m'), findsOneWidget);
    expect(find.byType(SampleChip), findsWidgets);
  });

  testWidgets('dashboard shows empty states when there is no real data',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DashboardScreen(),
        FakeHealthRepository(
          dashboard: const DashboardData(steps: null, sleep: null),
        ),
      ),
    );
    await tester.pump(); // start the future
    await tester.pump(const Duration(milliseconds: 800)); // resolve + rebuild

    expect(find.text('No steps recorded yet today'), findsOneWidget);
    expect(find.text('No data'), findsOneWidget); // sleep card
    expect(find.byType(SampleChip), findsNothing);
  });

  testWidgets('insights shows averages and the custom insight', (tester) async {
    final mock = MockHealthSource();
    await tester.pumpWidget(
      _wrap(
        const InsightsScreen(),
        FakeHealthRepository(
          insights: InsightsData.compute(
            weekSteps: mock.weeklySteps(),
            weekSleep: mock.weeklySleep(),
            isSample: true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Avg steps'), findsOneWidget);
    expect(find.text('Avg sleep'), findsOneWidget);
    expect(
      find.textContaining('Your average steps are', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('data-source toggle switches between live and sample data',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DashboardScreen(),
        FakeHealthRepository(
          dashboard: const DashboardData(
            steps: 8240,
            sleep: Duration(hours: 7, minutes: 18),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    // Live: real (fake repo) steps, no sample chip.
    expect(find.text('8,240'), findsOneWidget);
    expect(find.byType(SampleChip), findsNothing);

    // Toggle → sample data (built from MockHealthSource: 2,450 steps).
    await tester.tap(find.byType(DataSourceToggle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('2,450'), findsOneWidget);
    expect(find.byType(SampleChip), findsWidgets);

    // Toggle back → live again.
    await tester.tap(find.byType(DataSourceToggle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('8,240'), findsOneWidget);
    expect(find.byType(SampleChip), findsNothing);
  });

  // Layout regression: stress data (big numbers) on small screens and an
  // enlarged text scale must never overflow. Any overflow surfaces as an
  // exception during layout, captured by takeException().
  group('no content overflow', () {
    // Worst case for width: a 6-digit step count + suffixes.
    final mock = MockHealthSource();
    FakeHealthRepository stressRepo() => FakeHealthRepository(
          dashboard: const DashboardData(
            steps: 123456,
            sleep: Duration(hours: 8, minutes: 45),
            isSample: true,
          ),
          insights: InsightsData.compute(
            weekSteps: mock.weeklySteps(),
            weekSleep: mock.weeklySleep(),
            isSample: true,
          ),
        );

    Future<void> pumpScreen(
      WidgetTester tester,
      Widget screen,
      Size size, {
      double textScale = 1.0,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_wrap(screen, stressRepo(), textScale: textScale));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump(const Duration(milliseconds: 800));
    }

    const narrowPhone = Size(300, 640);
    const shortLandscape = Size(640, 300);

    testWidgets('dashboard — narrow phone', (tester) async {
      await pumpScreen(tester, const DashboardScreen(), narrowPhone);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dashboard — narrow phone, large text', (tester) async {
      await pumpScreen(tester, const DashboardScreen(), narrowPhone,
          textScale: 1.5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dashboard — short landscape', (tester) async {
      await pumpScreen(tester, const DashboardScreen(), shortLandscape);
      expect(tester.takeException(), isNull);
    });

    testWidgets('insights — narrow phone', (tester) async {
      await pumpScreen(tester, const InsightsScreen(), narrowPhone);
      expect(tester.takeException(), isNull);
    });

    testWidgets('insights — narrow phone, large text', (tester) async {
      await pumpScreen(tester, const InsightsScreen(), narrowPhone,
          textScale: 1.5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('insights — short landscape', (tester) async {
      await pumpScreen(tester, const InsightsScreen(), shortLandscape);
      expect(tester.takeException(), isNull);
    });
  });
}
