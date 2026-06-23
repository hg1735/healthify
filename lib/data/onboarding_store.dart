import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, across launches, where the user is in onboarding:
/// whether they've opened the app before and whether they last granted access.
///
/// On Android the live `hasPermissions` check (health 13.3.1) is authoritative
/// and is the source of truth for routing; [permissionGranted] is only a cached
/// fallback for the rare case that check can't return a definite answer.
class OnboardingStore {
  OnboardingStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kLaunched = 'has_launched_before';
  static const _kGranted = 'permission_granted';

  /// True once the first-run welcome has been shown.
  bool get hasLaunchedBefore => _prefs.getBool(_kLaunched) ?? false;
  Future<void> markLaunched() => _prefs.setBool(_kLaunched, true);

  /// True if the user granted access in a previous (or this) session.
  bool get permissionGranted => _prefs.getBool(_kGranted) ?? false;
  Future<void> setPermissionGranted(bool value) =>
      _prefs.setBool(_kGranted, value);
}
