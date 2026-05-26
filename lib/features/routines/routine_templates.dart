import 'package:drift/drift.dart' show Value;

import '../../core/database/app_database.dart';

/// A ready-made routine the user can add and then edit freely.
class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.description,
    required this.steps,
  });
  final String id;
  final String name;
  final String emoji;
  final int color;
  final String description;
  final List<StepTemplate> steps;

  bool get isDayPlan => steps.any((s) => s.time != null || s.anchor != null);
}

class StepTemplate {
  const StepTemplate(
    this.title, {
    this.time,
    this.anchor,
    this.offset = 0,
    this.seconds,
    this.note,
    this.link,
  });
  final String title;

  /// "HH:MM" fixed time (also the fallback for anchored steps).
  final String? time;
  final String? anchor;
  final int offset;
  final int? seconds;
  final String? note;
  final String? link;

  int? get minutes {
    if (time == null) return null;
    final p = time!.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }
}

/// Inserts [t] as a new routine. Returns the new routine id.
Future<int> installTemplate(AppDatabase db, RoutineTemplate t) {
  return db.createRoutine(
    RoutinesCompanion.insert(
      name: t.name,
      emoji: Value(t.emoji),
      colorValue: t.color,
      createdAt: DateTime.now(),
    ),
    [
      for (final s in t.steps)
        RoutineStepsCompanion.insert(
          routineId: 0, // replaced by createRoutine
          position: 0, // replaced by createRoutine
          title: s.title,
          note: Value(s.note),
          durationSeconds: Value(s.seconds),
          timeOfDay: Value(s.minutes),
          anchor: Value(s.anchor),
          offsetMinutes: Value(s.offset),
          link: Value(s.link),
        ),
    ],
  );
}

const routineTemplates = <RoutineTemplate>[
  RoutineTemplate(
    id: 'early_riser',
