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
    'Stand tall and lift one knee toward hip height.',
    'Swing the opposite arm forward as the knee rises.',
    'Alternate sides at a steady rhythm.',
  ]),
  ExerciseDef('arm_circles', 'Arm Circles', 'shoulders', 'none', 'reps', [
    'Stretch your arms out to the sides at shoulder height.',
    'Draw small circles, growing them gradually larger.',
    'Reverse direction halfway through.',
  ]),
  ExerciseDef('leg_swings', 'Leg Swings (Front–Back)', 'mobility', 'wall',
      'reps', [
    'Hold a wall for balance and stand on one leg.',
    'Swing the free leg forward and back in a controlled arc.',
    'Keep your torso upright; switch legs after the set.',
  ], secondary: ['hamstrings', 'glutes']),
  ExerciseDef('jumping_jacks', 'Jumping Jacks', 'cardio', 'none', 'reps', [
    'Start with feet together and arms by your sides.',
    'Jump the feet wide while raising the arms overhead.',
    'Jump back to the start. For low impact, step out instead.',
  ], secondary: ['full_body']),
  ExerciseDef('torso_twists', 'Torso Twists', 'obliques', 'none', 'reps', [
    'Stand with feet shoulder-width apart, arms loosely bent.',
    'Rotate your upper body to one side, then the other.',
    'Let the hips stay mostly forward; move smoothly.',
  ]),
  ExerciseDef('lunge_with_reach', 'Lunge with Reach', 'quads', 'none', 'reps',
      [
    'Step forward into a lunge, lowering the back knee.',
    'Reach both arms overhead as you lower.',
    'Push back to standing and alternate legs.',
  ], secondary: ['glutes', 'mobility']),

  // ----------------------------------------------------------- Stretches
  ExerciseDef('hamstring_stretch', 'Hamstring Stretch', 'hamstrings', 'none',
      'time', [
    'Extend one leg forward with the heel down and toes up.',
    'Hinge at the hips with a flat back and reach toward the toes.',
    'Hold, breathing slowly, then switch legs.',
  ]),
  ExerciseDef('quad_stretch', 'Standing Quad Stretch', 'quads', 'none', 'time',
