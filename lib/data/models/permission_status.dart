/// Whether Health Connect can be used on this device.
enum HealthAvailability {
  /// Installed and usable.
  available,

  /// Missing or needs an update — installing may fix it.
  needsInstall,

  /// Platform doesn't support Health Connect (e.g. not Android).
  unsupported,
}

/// Where the user is in the Health Connect permission flow.
///
/// A sealed type so the UI handles every case exhaustively (no boolean soup).
sealed class PermissionState {
  const PermissionState();
}

/// Health Connect is available but access hasn't been requested yet —
/// show the welcome/rationale screen.
class PermissionUnknown extends PermissionState {
  const PermissionUnknown();
}

/// The user granted access.
class PermissionGranted extends PermissionState {
  const PermissionGranted();
}

/// The user declined; offer a retry and a path to settings.
class PermissionDenied extends PermissionState {
  const PermissionDenied();
}

/// Health Connect can't be used on this device.
/// [canInstall] is true when installing/updating it may resolve the issue.
class HealthConnectUnavailable extends PermissionState {
  final bool canInstall;
  const HealthConnectUnavailable({required this.canInstall});
}
