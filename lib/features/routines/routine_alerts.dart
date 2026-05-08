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
