import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/faith/prayer_alerts.dart';
import 'features/routines/routine_alerts.dart';

class SerenityApp extends ConsumerWidget {
  const SerenityApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    // Keeps prayer reminders scheduled in line with settings.
    ref.watch(prayerAlertSyncProvider);
    ref.watch(routineAlertSyncProvider);
    return MaterialApp.router(
      title: 'Serenity',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: appRouter,
      builder: (context, child) => _WebFrame(child: child!),
    );
  }
}

/// In a wide browser window, keeps the app as a centred phone-width column.
/// Everywhere else it changes nothing.
class _WebFrame extends StatelessWidget {
  const _WebFrame({required this.child});
  final Widget child;

  static const _maxWidth = 600.0;

  @override
