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

/// Roughly how many exercises fit in [minutes] (3 sets each with rest).
int exerciseCountFor(int minutes) => (minutes / 4).round().clamp(3, 12);

/// Builds a workout from [library] using only [equipment] (household items
/// count when bodyweight is chosen), spread across [groups].
/// Deterministic for a given [seed], so "shuffle" just changes the seed.
List<GeneratedItem> generateWorkout({
  required List<Exercise> library,
  required Set<String> equipment,
  required Set<String> groups,
  required int minutes,
  int seed = 0,
}) {
  final rnd = math.Random(seed);
  final allowed = {...equipment, if (equipment.contains('none')) ...householdEquipment};
  final pool = library
      .where((e) => isMainWork(e) && allowed.contains(e.equipment) && !e.archived)
      .toList();

  // Muscles to cycle through; "Full body" (or nothing) means a balanced mix.
  final wanted = groups.isEmpty || groups.contains('Full body')
      ? const ['Legs', 'Chest', 'Back', 'Core', 'Glutes', 'Shoulders', 'Arms']
      : groups.where(targetGroups.containsKey).toList();

  final byGroup = <String, List<Exercise>>{
    for (final g in wanted)
      g: (pool.where((e) => targetGroups[g]!.contains(e.primaryMuscle)).toList()
        ..shuffle(rnd)),
  };
  final count = exerciseCountFor(minutes);
  final picked = <Exercise>[];
  var round = 0;
  while (picked.length < count) {
    var addedThisRound = false;
    for (final g in wanted) {
      if (picked.length >= count) break;
      final list = byGroup[g]!;
      final next = list.where((e) => !picked.contains(e)).firstOrNull;
      if (next != null) {
        picked.add(next);
        addedThisRound = true;
      }
    }
    if (!addedThisRound || ++round > 20) break; // pool exhausted
  }

  return [
    for (final e in picked)
      switch (e.kind) {
        'time' => GeneratedItem(e, 3, seconds: 30),
        'weight_reps' => GeneratedItem(e, 3, reps: 10),
        _ => GeneratedItem(e, 3, reps: e.primaryMuscle == 'cardio' ? 20 : 12),
      },
  ];
}

/// A replacement for [current] working the same muscle, from the same pool.
Exercise? swapFor(Exercise current, List<GeneratedItem> plan,
    List<Exercise> library, Set<String> equipment, int seed) {
  final allowed = {...equipment, if (equipment.contains('none')) ...householdEquipment};
  final used = plan.map((p) => p.exercise.id).toSet();
  final options = library
      .where((e) =>
          isMainWork(e) &&
          allowed.contains(e.equipment) &&
          e.primaryMuscle == current.primaryMuscle &&
          !used.contains(e.id))
      .toList()
    ..shuffle(math.Random(seed));
  return options.firstOrNull;
}
