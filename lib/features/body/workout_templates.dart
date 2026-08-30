import 'package:drift/drift.dart' show Value;

import '../../core/database/app_database.dart';

/// One exercise in a starter plan.
class PlanSlot {
  const PlanSlot(this.key,
      {this.sets = 3, this.reps, this.seconds, this.rest = 60, this.note});
  final String key;
  final int sets;
  final int? reps;
  final int? seconds;
  final int rest;
  final String? note;
}

class PlanDef {
  const PlanDef(this.name, this.color, this.slots, {this.note});
  final String name;
  final int color;
  final String? note;
  final List<PlanSlot> slots;
}

/// Starter plans built from the user's own workout plan.
const starterPlans = <PlanDef>[
  PlanDef('Warm-up', 0xFFE9A23B, note: '10 minutes before every workout', [
    PlanSlot('march_in_place', sets: 1, seconds: 60, rest: 10),
    PlanSlot('arm_circles', sets: 1, reps: 10, rest: 10,
        note: '10 forward, 10 backward'),
    PlanSlot('leg_swings', sets: 1, reps: 10, rest: 10, note: 'Each leg'),
    PlanSlot('jumping_jacks', sets: 1, reps: 20, rest: 10),
    PlanSlot('bodyweight_squat', sets: 1, reps: 10, rest: 10),
    PlanSlot('lunge_with_reach', sets: 1, reps: 10, rest: 10,
        note: 'Each leg'),
    PlanSlot('torso_twists', sets: 1, reps: 10, rest: 10, note: 'Each side'),
  ]),
  PlanDef('Full-body stretch', 0xFF8BAA4B, note: '10 minutes after training', [
    PlanSlot('hamstring_stretch', sets: 2, seconds: 30, rest: 5,
        note: 'One set per leg'),
    PlanSlot('quad_stretch', sets: 2, seconds: 30, rest: 5,
        note: 'One set per leg'),
    PlanSlot('calf_stretch', sets: 2, seconds: 30, rest: 5,
        note: 'One set per leg'),
    PlanSlot('chest_stretch', sets: 1, seconds: 30, rest: 5),
    PlanSlot('shoulder_stretch', sets: 2, seconds: 30, rest: 5,
        note: 'One set per arm'),
    PlanSlot('hip_flexor_stretch', sets: 2, seconds: 30, rest: 5,
        note: 'One set per side'),
    PlanSlot('glute_stretch', sets: 2, seconds: 30, rest: 5,
        note: 'One set per side'),
    PlanSlot('cat_cow', sets: 1, reps: 10, rest: 5),
    PlanSlot('childs_pose', sets: 1, seconds: 60, rest: 0),
  ]),
  PlanDef('Core', 0xFFD0646B, [
    PlanSlot('crunch', reps: 15),
    PlanSlot('machine_crunch', reps: 15),
    PlanSlot('leg_raise', reps: 12),
    PlanSlot('mountain_climbers', reps: 20, note: '1 rep = 1 leg'),
    PlanSlot('russian_twist', reps: 14),
    PlanSlot('plank', seconds: 30),
    PlanSlot('side_plank', sets: 2, seconds: 30, note: 'Each side'),
  ]),
  PlanDef('Lower body', 0xFF3E8ED0, [
    PlanSlot('bodyweight_squat', reps: 15, note: 'Drive through your heels'),
    PlanSlot('side_leg_raise', reps: 12, note: 'Each side'),
    PlanSlot('step_up', reps: 12),
    PlanSlot('glute_bridge', reps: 15),
    PlanSlot('thigh_squeeze', sets: 2, seconds: 30),
  ]),
  PlanDef('Upper body', 0xFF6C63B5, [
    PlanSlot('knee_push_up', reps: 10),
    PlanSlot('band_row', reps: 12),
    PlanSlot('shoulder_press_db', reps: 12),
    PlanSlot('tricep_dip', reps: 10),
    PlanSlot('bicep_curl', reps: 12),
    PlanSlot('machine_crunch', reps: 15),
  ]),
  PlanDef('Elliptical intervals', 0xFF4E9B8F,
      note: '3 min easy · 7 × (1 min fast, 1 min slow) · 2 min cool-down', [
    PlanSlot('elliptical', sets: 1, seconds: 15 * 60, rest: 0),
  ]),
  PlanDef('Evening full-body burn', 0xFFB5679E, note: '30 minutes', [
    PlanSlot('elliptical', sets: 1, seconds: 15 * 60, rest: 60,
        note: 'Steady pace, use the arm handles'),
    PlanSlot('wall_push_up', sets: 1, reps: 50, rest: 30),
    PlanSlot('arm_raises', sets: 1, reps: 50, rest: 30),
    PlanSlot('tricep_dip', sets: 1, reps: 50, rest: 30),
    PlanSlot('plank', sets: 1, seconds: 50, rest: 30),
    PlanSlot('toe_touches', sets: 1, reps: 50, rest: 30),
    PlanSlot('glute_bridge', sets: 1, reps: 50, rest: 30),
    PlanSlot('standing_oblique_crunch', sets: 1, reps: 50, rest: 30,
        note: '25 each side'),
    PlanSlot('mountain_climbers', sets: 1, reps: 50, rest: 0,
        note: 'Optional'),
  ]),
  PlanDef('Skipping', 0xFF7A7A7A, note: 'Morning and evening', [
    PlanSlot('skipping', sets: 1, seconds: 5 * 60, rest: 0),
  ]),
];

/// Installs [plan] as a workout template. Returns its id.
Future<int> installPlan(AppDatabase db, PlanDef plan) async {
  final slots = <TemplateExercisesCompanion>[];
  for (final s in plan.slots) {
    final ex = await db.exerciseByKey(s.key);
    if (ex == null) {
      throw StateError('Starter plan "${plan.name}" uses unknown exercise ${s.key}');
    }
    slots.add(TemplateExercisesCompanion.insert(
      templateId: 0, // replaced by createWorkoutTemplate
      exerciseId: ex.id,
      position: 0, // replaced by createWorkoutTemplate
      sets: Value(s.sets),
      targetReps: Value(s.reps),
      targetSeconds: Value(s.seconds),
      restSeconds: Value(s.rest),
      note: Value(s.note),
    ));
  }
  return db.createWorkoutTemplate(
    WorkoutTemplatesCompanion.insert(
      name: plan.name,
      colorValue: plan.color,
      createdAt: DateTime.now(),
      note: Value(plan.note),
    ),
    slots,
  );
}
