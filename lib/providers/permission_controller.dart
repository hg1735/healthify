import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/health_repository.dart';
import '../data/models/permission_status.dart';
import '../data/onboarding_store.dart';
import 'health_providers.dart';

class PermissionController extends AsyncNotifier<PermissionState> {
  HealthRepository get _repo => ref.read(healthRepositoryProvider);
  OnboardingStore get _store => ref.read(onboardingStoreProvider);

  @override
  Future<PermissionState> build() async {
    final availability = await _repo.availability();
    switch (availability) {
      case HealthAvailability.needsInstall:
        return const HealthConnectUnavailable(canInstall: true);
      case HealthAvailability.unsupported:
        return const HealthConnectUnavailable(canInstall: false);
      case HealthAvailability.available:
        break;
    }

    if (await _isGranted()) return const PermissionGranted();

    // First-run shows a warm welcome once; subsequent denials show the nudge.
    if (!_store.hasLaunchedBefore) {
      await _store.markLaunched();
      return const PermissionUnknown();
    }
    return const PermissionDenied();
  }

  /// On Android (the only platform we support here), health 13.3.1 answers
  /// `hasPermissions` from Health Connect's `getGrantedPermissions()`, so it
  /// reflects a revoke done later in system settings. Trust a definite answer
  /// and keep our cached flag in sync; only fall back to the cache on the rare
  /// `null` (can't determine).
  Future<bool> _isGranted() async {
    final live = await _repo.hasPermissions();
    if (live != null) {
      if (live != _store.permissionGranted) {
        await _store.setPermissionGranted(live);
      }
      return live;
    }
    return _store.permissionGranted;
  }

  /// Open the Health Connect grant sheet and record the outcome.
  Future<void> request() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final granted = await _repo.requestPermissions();
      await _store.setPermissionGranted(granted);
      return granted ? const PermissionGranted() : const PermissionDenied();
    });
  }

  Future<void> install() => _repo.installHealthConnect();

  /// Opens HC settings when in-app dialog is locked. Returns false if no screen could be opened.
  Future<bool> openSettings() => _repo.openHealthConnectSettings();

  /// Re-evaluate availability/permission (e.g. after returning from settings).
  Future<void> recheck() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  /// Re-check on resume without loading flash; detects revokes in system settings while backgrounded.
  Future<void> revalidate() async {
    final previous = state.asData?.value;
    final next = await AsyncValue.guard(build);
    if (next.asData?.value.runtimeType != previous.runtimeType) {
      state = next;
    }
  }
}

final permissionControllerProvider =
    AsyncNotifierProvider<PermissionController, PermissionState>(
        PermissionController.new);
