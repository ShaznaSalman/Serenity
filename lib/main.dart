import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/app_providers.dart';
import 'core/router/app_router.dart';
import 'features/faith/prayer_alerts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Tapping a reminder opens the screen it belongs to.
  PrayerAlertService.instance.onOpen = (route) {
    if (route == null || !route.startsWith('/')) return;
    route == '/faith' ? appRouter.go(route) : appRouter.push(route);
  };
  try {
    await PrayerAlertService.instance.init();
  } catch (e) {
    // Reminders are optional; never block the app from starting.
    debugPrint('Notification setup failed: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const SerenityApp(),
    ),
  );
}
