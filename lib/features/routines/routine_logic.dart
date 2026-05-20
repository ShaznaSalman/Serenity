import '../../core/database/app_database.dart';
import '../../core/database/streak.dart';
import '../faith/faith_providers.dart' show LocalPrayerTimes;

/// Prayer times a step or routine can be anchored to.
const anchorLabels = <String, String>{
  'fajr': 'Fajr',
  'sunrise': 'Sunrise',
  'dhuhr': 'Dhuhr',
  'asr': 'Asr',
  'maghrib': 'Maghrib',
  'isha': 'Isha',
};

const weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Whether a routine with weekday bitmask [days] runs on [day].
bool runsOn(int days, DateTime day) => days & (1 << (day.weekday - 1)) != 0;

/// Minutes after midnight for something with a fixed [timeOfDay] and/or a
/// prayer [anchor]. An anchor wins when prayer times are known; otherwise the
/// fixed time is the fallback. Null means "untimed".
int? effectiveMinutes({
  int? timeOfDay,
  String? anchor,
  int offsetMinutes = 0,
  LocalPrayerTimes? prayers,
}) {
  if (anchor != null && prayers != null && anchorLabels.containsKey(anchor)) {
    final t = prayers.timeOf(anchor);
    return (t.hour * 60 + t.minute + offsetMinutes).clamp(0, 24 * 60 - 1);
  }
  return timeOfDay;
}

String formatMinutes(int m) {
  final h = m ~/ 60, min = m % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${min.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}

/// "Fajr − 5 min", "Asr", "Maghrib + 10 min".
String anchorText(String anchor, int offset) {
  final name = anchorLabels[anchor] ?? anchor;
  if (offset == 0) return name;
  return '$name ${offset < 0 ? '−' : '+'} ${offset.abs()} min';
}

/// One row on Today's timeline: either a single timed step, or a whole
/// routine that has its own start time.
class TimelineItem {
  const TimelineItem({
    required this.minutes,
    required this.routine,
    this.step,
    this.routineSteps = const [],
  });
  final int minutes;
  final Routine routine;
  final RoutineStep? step;

  /// For routine entries: the routine's steps (to show progress).
  final List<RoutineStep> routineSteps;

  bool get isRoutine => step == null;
  String get title => step?.title ?? routine.name;
}

/// Builds the timeline for [day] from active routines and their steps.
List<TimelineItem> buildTimeline({
  required List<Routine> routines,
  required List<RoutineStep> steps,
  required DateTime day,
  LocalPrayerTimes? prayers,
}) {
  final byRoutine = <int, List<RoutineStep>>{};
  for (final s in steps) {
    (byRoutine[s.routineId] ??= []).add(s);
  }
  final items = <TimelineItem>[];
  for (final r in routines) {
    if (r.archived || !runsOn(r.days, day)) continue;
    final rSteps = byRoutine[r.id] ?? const <RoutineStep>[];
    final rMin = effectiveMinutes(
        timeOfDay: r.timeOfDay,
        anchor: r.anchor,
        offsetMinutes: r.offsetMinutes,
        prayers: prayers);
    if (rMin != null) {
      items.add(TimelineItem(minutes: rMin, routine: r, routineSteps: rSteps));
      continue; // a scheduled routine shows as one entry
    }
    for (final s in rSteps) {
      final m = effectiveMinutes(
          timeOfDay: s.timeOfDay,
          anchor: s.anchor,
          offsetMinutes: s.offsetMinutes,
          prayers: prayers);
      if (m != null) items.add(TimelineItem(minutes: m, routine: r, step: s));
    }
  }
  // Stable sort: ties keep routine/step order.
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final c = a.$2.minutes.compareTo(b.$2.minutes);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final e in indexed) e.$2];
}

/// Index of the item happening "now": the last one that has started.
/// -1 before the first item.
int currentIndex(List<TimelineItem> items, DateTime now) {
  final m = now.hour * 60 + now.minute;
  var idx = -1;
  for (var i = 0; i < items.length; i++) {
    if (items[i].minutes <= m) idx = i;
  }
  return idx;
}

/// Consecutive-day streak of fully completing [routine].
/// A day counts when every current step was done that day.
int routineStreak({
  required Routine routine,
  required List<RoutineStep> steps,
  required List<StepCompletion> completions,
  required DateTime now,
}) {
  final ids = {for (final s in steps) if (s.routineId == routine.id) s.id};
  if (ids.isEmpty) return 0;
  final perDay = <DateTime, int>{};
  for (final c in completions) {
    if (ids.contains(c.stepId)) {
      final d = dayOf(c.day);
      perDay[d] = (perDay[d] ?? 0) + 1;
    }
  }
  final fullDays = {
    for (final e in perDay.entries)
      if (e.value >= ids.length) e.key,
  };
  return computeStreak(fullDays, now);
}
