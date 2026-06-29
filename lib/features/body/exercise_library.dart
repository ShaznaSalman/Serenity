/// Built-in exercise library. Instructions are original to Serenity.
///
/// Built-ins are synced into the Exercises table by [key] on every launch,
/// so adding or fixing an entry here reaches existing installs.
library;

const muscleLabels = <String, String>{
  'chest': 'Chest',
  'upper_back': 'Upper back',
  'lats': 'Lats',
  'lower_back': 'Lower back',
  'traps': 'Traps',
  'shoulders': 'Shoulders',
  'rear_delts': 'Rear delts',
  'biceps': 'Biceps',
  'triceps': 'Triceps',
  'forearms': 'Forearms',
  'abs': 'Abs',
  'obliques': 'Obliques',
  'glutes': 'Glutes',
  'quads': 'Quads',
  'hamstrings': 'Hamstrings',
  'adductors': 'Inner thighs',
  'abductors': 'Outer thighs',
  'calves': 'Calves',
  'full_body': 'Full body',
  'cardio': 'Cardio',
  'mobility': 'Mobility',
};

const equipmentLabels = <String, String>{
  'none': 'Bodyweight',
  'dumbbell': 'Dumbbells',
  'barbell': 'Barbell',
  'kettlebell': 'Kettlebell',
  'cable': 'Cable',
  'machine': 'Machine',
  'band': 'Resistance band',
  'bench': 'Bench',
  'pullup_bar': 'Pull-up bar',
  'elliptical': 'Elliptical',
  'treadmill': 'Treadmill',
  'bike': 'Exercise bike',
  'rope': 'Skipping rope',
  'wall': 'Wall',
  'block': 'Block / pillow',
  'chair': 'Chair',
  'step': 'Step',
};

/// What a set records.
const kindLabels = <String, String>{
  'weight_reps': 'Weight × reps',
  'reps': 'Reps',
  'time': 'Time',
  'distance_time': 'Distance + time',
};

class ExerciseDef {
  const ExerciseDef(
    this.key,
    this.name,
    this.primary,
    this.equipment,
    this.kind,
    this.steps, {
    this.secondary = const [],
  });
  final String key;
  final String name;
  final String primary;
  final List<String> secondary;
  final String equipment;
  final String kind;
  final List<String> steps;
}

const exerciseLibrary = <ExerciseDef>[
  // ----------------------------------------------------------- Warm-up
  ExerciseDef('march_in_place', 'March in Place', 'cardio', 'none', 'time', [
