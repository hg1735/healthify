import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/onboarding_store.dart';
import 'providers/health_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        onboardingStoreProvider.overrideWithValue(OnboardingStore(prefs)),
      ],
      child: const HealthifyApp(),
    ),
  );
}
