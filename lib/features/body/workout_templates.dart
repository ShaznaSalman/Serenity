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
