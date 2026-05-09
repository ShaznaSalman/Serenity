import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../faith/faith_providers.dart';
import '../faith/faith_settings.dart';
import '../faith/prayer_alerts.dart';
import 'routine_logic.dart';
import 'routine_providers.dart';

/// Routine reminders use ids [_base, _base + _size).
const _base = 20000;
const _size = 2000;
const _perDay = 300;

/// How many days ahead routine reminders are planned. Kept short because
/// Android caps an app at roughly 500 pending alarms (prayer reminders
/// use up to 70 of those).
const routineAlertDays = 3;

/// Pure planning step for routine/step reminders from [now] onward.
List<ScheduledNote> planRoutineAlerts({
  required List<Routine> routines,
  required List<RoutineStep> steps,
  required FaithSettings faith,
  required DateTime now,
  int days = routineAlertDays,
}) {
  final out = <ScheduledNote>[];
  final start = dayOf(now);
  for (var d = 0; d < days; d++) {
    final day = start.add(Duration(days: d));
    final items = buildTimeline(
      routines: routines,
      steps: steps,
      day: day,
      prayers: computePrayerTimes(faith, day),
    );
    var k = 0;
    for (final item in items) {
      final remind = item.step?.remind ?? item.routine.remind;
      if (!remind) continue;
      final at = day.add(Duration(minutes: item.minutes));
      if (!at.isAfter(now) || k >= _perDay) continue;
      out.add(ScheduledNote(
        _base + d * _perDay + k++,
        at,
        item.isRoutine
            ? 'Time for ${item.routine.name}'
            : item.title,
        item.isRoutine
            ? '${item.routineSteps.length} steps · tap to start'
            : item.step!.note ?? item.routine.name,
        item.isRoutine
            ? '/routines/${item.routine.id}/play'
            : item.step!.link ?? '/plan',
      ));
    }
  }
  return out;
}

/// Asks for notification permission the first time a reminder is turned on.
Future<void> ensureReminderPermission() =>
    PrayerAlertService.instance.requestPermission();

/// Keeps routine reminders scheduled. Watched once from the app root.
final routineAlertSyncProvider = Provider<void>((ref) {
  final routines = ref.watch(routinesProvider).value;
  final steps = ref.watch(activeStepsProvider).value;
  if (routines == null || steps == null) return; // still loading
  ref.watch(faithSettingsProvider.select(
      (s) => (s.latitude, s.longitude, s.methodKey, s.hanafiAsr)));
  ref.watch(todayProvider);
  final items = planRoutineAlerts(
    routines: routines,
    steps: steps,
    faith: ref.read(faithSettingsProvider),
    now: DateTime.now(),
  );
  _pending = _pending
      .then((_) => PrayerAlertService.instance.replaceRange(
            base: _base,
            size: _size,
            channelId: 'routines',
            channelName: 'Routines',
            items: items,
          ))
      .catchError((Object e) {
    debugPrint('Routine reminder scheduling failed: $e');
  });
});

Future<void> _pending = Future.value();
