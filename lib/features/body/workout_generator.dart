import 'dart:math' as math;

import '../../core/database/app_database.dart';

/// Equipment you can assume at home whenever "bodyweight" is chosen.
const householdEquipment = {'none', 'wall', 'chair', 'step', 'block'};

/// Warm-up and stretch moves aren't picked as main exercises.
const _notMainWork = {
  'march_in_place', 'arm_circles', 'leg_swings', 'torso_twists',
  'shoulder_circles', 'childs_pose', 'standing_forward_fold', 'cat_cow',
};

bool isMainWork(Exercise e) =>
    !_notMainWork.contains(e.key) &&
    e.primaryMuscle != 'mobility' &&
    !(e.key ?? '').contains('stretch') &&
    e.kind != 'distance_time';

/// Muscle groups offered in the generator, mapped to library muscles.
const targetGroups = <String, Set<String>>{
  'Full body': {},
  'Chest': {'chest'},
  'Back': {'upper_back', 'lats', 'lower_back', 'traps', 'rear_delts'},
  'Shoulders': {'shoulders', 'rear_delts'},
  'Arms': {'biceps', 'triceps', 'forearms'},
  'Core': {'abs', 'obliques'},
  'Glutes': {'glutes', 'abductors'},
  'Legs': {'quads', 'hamstrings', 'adductors', 'calves'},
  'Cardio': {'cardio', 'full_body'},
};

/// One generated exercise with its prescription.
class GeneratedItem {
  const GeneratedItem(this.exercise, this.sets, {this.reps, this.seconds});
  final Exercise exercise;
  final int sets;
  final int? reps;
  final int? seconds;
}
