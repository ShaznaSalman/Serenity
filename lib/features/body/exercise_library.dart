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
      [
    'Stand on one leg, holding a wall if needed.',
    'Bend the other knee and hold the ankle behind you.',
    'Draw the heel toward your glutes with knees close together.',
  ]),
  ExerciseDef('calf_stretch', 'Calf Stretch', 'calves', 'wall', 'time', [
    'Face a wall and step one foot back.',
    'Keep the back leg straight and press the heel down.',
    'Lean into the wall until you feel the calf stretch.',
  ]),
  ExerciseDef('chest_stretch', 'Doorway Chest Stretch', 'chest', 'wall',
      'time', [
    'Place a forearm on a wall or door frame at shoulder height.',
    'Step slightly forward and turn your body away.',
    'Hold the stretch across the front of the chest.',
  ]),
  ExerciseDef('shoulder_stretch', 'Cross-Body Shoulder Stretch', 'shoulders',
      'none', 'time', [
    'Bring one arm across your chest.',
    'Use the other arm to draw it gently closer.',
    'Keep both shoulders relaxed and down.',
  ]),
  ExerciseDef('hip_flexor_stretch', 'Kneeling Hip Flexor Stretch', 'mobility',
      'none', 'time', [
    'Kneel on one knee with the other foot forward.',
    'Tuck the pelvis slightly and shift forward.',
    'Feel the stretch at the front of the back hip.',
  ], secondary: ['quads']),
  ExerciseDef('glute_stretch', 'Figure-Four Glute Stretch', 'glutes', 'none',
      'time', [
    'Lie on your back and cross one ankle over the other knee.',
    'Pull the uncrossed leg toward your chest.',
    'Keep your head and shoulders relaxed on the floor.',
  ]),
  ExerciseDef('cat_cow', 'Cat–Cow', 'mobility', 'none', 'reps', [
    'Start on hands and knees.',
    'Inhale, drop the belly and lift the head (cow).',
    'Exhale, round the spine and tuck the chin (cat).',
  ], secondary: ['lower_back']),
  ExerciseDef('childs_pose', "Child's Pose", 'mobility', 'none', 'time', [
    'Kneel and sit back toward your heels.',
    'Stretch your arms forward and rest your forehead down.',
    'Breathe slowly into your back.',
  ], secondary: ['lower_back']),
  ExerciseDef('standing_forward_fold', 'Standing Forward Fold', 'hamstrings',
      'none', 'time', [
    'Stand tall, then hinge at the hips.',
    'Let your head and arms hang heavy.',
    'Soften the knees if your lower back pulls.',
  ], secondary: ['lower_back']),

  // ---------------------------------------------------------------- Core
  ExerciseDef('crunch', 'Crunches', 'abs', 'none', 'reps', [
    'Lie on your back with knees bent and feet flat.',
    'Exhale and curl your shoulders off the floor.',
    'Inhale as you lower with control.',
  ]),
  ExerciseDef('machine_crunch', 'Machine Crunch', 'abs', 'machine',
      'weight_reps', [
    'Set the seat so the pads sit at chest height.',
    'Exhale and curl your torso down against the resistance.',
    'Inhale and return slowly without letting the stack rest.',
  ]),
  ExerciseDef('leg_raise', 'Lying Leg Raises', 'abs', 'none', 'reps', [
    'Lie flat with hands under your hips.',
    'Exhale and raise straight legs toward the ceiling.',
    'Inhale and lower slowly, stopping before the floor.',
  ]),
  ExerciseDef('hanging_knee_raise', 'Hanging Knee Raise', 'abs', 'pullup_bar',
      'reps', [
    'Hang from a bar with straight arms.',
    'Exhale and draw your knees toward your chest.',
    'Lower with control; avoid swinging.',
  ], secondary: ['forearms']),
  ExerciseDef('mountain_climbers', 'Mountain Climbers', 'abs', 'none', 'reps',
      [
    'Start in a high plank, hands under shoulders.',
    'Drive one knee toward your chest, then switch quickly.',
    'Keep hips level and breathe rhythmically. One leg = one rep.',
  ], secondary: ['cardio', 'shoulders']),
  ExerciseDef('russian_twist', 'Russian Twists', 'obliques', 'none', 'reps', [
    'Sit with knees bent and lean back slightly.',
    'Exhale and rotate your torso to one side, then the other.',
    'Hold a weight to make it harder.',
  ], secondary: ['abs']),
  ExerciseDef('plank', 'Plank', 'abs', 'none', 'time', [
    'Rest on forearms and toes, elbows under shoulders.',
    'Make a straight line from head to heels.',
    'Brace your stomach and glutes; breathe steadily.',
  ], secondary: ['shoulders']),
  ExerciseDef('side_plank', 'Side Plank', 'obliques', 'none', 'time', [
    'Lie on your side, propped on one forearm.',
    'Lift your hips so your body forms a straight line.',
    'Hold, then switch sides.',
  ], secondary: ['abs', 'shoulders']),
  ExerciseDef('bicycle_crunch', 'Bicycle Crunch', 'obliques', 'none', 'reps',
      [
    'Lie back with hands lightly behind your head.',
    'Bring one elbow toward the opposite knee as the other leg extends.',
    'Alternate sides in a slow pedalling motion.',
  ], secondary: ['abs']),
  ExerciseDef('dead_bug', 'Dead Bug', 'abs', 'none', 'reps', [
    'Lie on your back, arms up, knees bent over hips.',
    'Lower one arm and the opposite leg toward the floor.',
    'Keep the lower back pressed down; return and switch.',
  ]),
  ExerciseDef('bird_dog', 'Bird Dog', 'lower_back', 'none', 'reps', [
    'Start on hands and knees.',
    'Reach one arm forward and the opposite leg back.',
    'Pause without tilting the hips, then switch.',
  ], secondary: ['glutes', 'abs']),
  ExerciseDef('standing_oblique_crunch', 'Standing Oblique Crunch',
      'obliques', 'none', 'reps', [
    'Stand with hands behind your head.',
    'Lift one knee to the side and bring the same elbow down to meet it.',
    'Alternate sides.',
  ]),
  ExerciseDef('standing_knee_raise', 'Standing Knee Raise', 'abs', 'none',
      'reps', [
    'Stand tall with your core tight.',
    'Lift one knee toward your chest, then lower.',
    'Alternate legs at a steady pace.',
  ]),
  ExerciseDef('toe_touches', 'Standing Toe Touches', 'hamstrings', 'none',
      'reps', [
    'Stand tall, then hinge at the hips.',
    'Reach your hands toward your toes.',
    'Rise back up, squeezing your glutes at the top.',
  ], secondary: ['abs']),

  // ----------------------------------------------------------- Lower body
  ExerciseDef('bodyweight_squat', 'Bodyweight Squat', 'quads', 'none', 'reps',
      [
    'Stand with feet shoulder-width apart.',
    'Inhale and sit your hips back and down.',
    'Exhale and drive through your heels to stand.',
  ], secondary: ['glutes']),
  ExerciseDef('goblet_squat', 'Goblet Squat', 'quads', 'dumbbell',
      'weight_reps', [
    'Hold a dumbbell vertically at your chest.',
    'Squat down between your knees, chest up.',
    'Drive up through your heels.',
  ], secondary: ['glutes']),
  ExerciseDef('barbell_squat', 'Barbell Back Squat', 'quads', 'barbell',
      'weight_reps', [
    'Rest the bar across your upper back and unrack it.',
    'Brace, then bend at hips and knees to at least parallel.',
    'Drive up, keeping your chest tall and knees tracking your toes.',
  ], secondary: ['glutes', 'lower_back']),
  ExerciseDef('front_squat', 'Front Squat', 'quads', 'barbell', 'weight_reps',
      [
    'Rest the bar on the front of your shoulders, elbows high.',
    'Squat down with an upright torso.',
    'Drive up without letting the elbows drop.',
  ], secondary: ['glutes', 'abs']),
  ExerciseDef('leg_press', 'Leg Press', 'quads', 'machine', 'weight_reps', [
    'Sit with your back flat and feet shoulder-width on the platform.',
    'Lower until your knees are about 90 degrees.',
    'Press back up without locking the knees.',
  ], secondary: ['glutes']),
  ExerciseDef('leg_extension', 'Leg Extension', 'quads', 'machine',
      'weight_reps', [
    'Sit with the pad on your lower shins.',
    'Straighten your legs, squeezing the thighs.',
    'Lower slowly.',
  ]),
  ExerciseDef('lying_leg_curl', 'Lying Leg Curl', 'hamstrings', 'machine',
      'weight_reps', [
    'Lie face down with the pad above your heels.',
    'Curl your heels toward your glutes.',
    'Lower with control.',
  ]),
  ExerciseDef('romanian_deadlift', 'Romanian Deadlift', 'hamstrings',
      'barbell', 'weight_reps', [
    'Hold the bar at your hips, knees soft.',
    'Push your hips back and slide the bar down your thighs.',
    'Stop when you feel the hamstrings stretch, then stand up.',
  ], secondary: ['glutes', 'lower_back']),
  ExerciseDef('dumbbell_rdl', 'Dumbbell Romanian Deadlift', 'hamstrings',
      'dumbbell', 'weight_reps', [
    'Hold dumbbells in front of your thighs.',
    'Hinge at the hips with a flat back, lowering the weights.',
    'Squeeze your glutes to stand.',
  ], secondary: ['glutes']),
  ExerciseDef('deadlift', 'Deadlift', 'lower_back', 'barbell', 'weight_reps',
      [
    'Stand with the bar over mid-foot and grip just outside your knees.',
    'Brace, flatten your back, and push the floor away.',
    'Stand tall, then lower the bar along the same path.',
  ], secondary: ['glutes', 'hamstrings', 'traps']),
  ExerciseDef('walking_lunge', 'Walking Lunges', 'quads', 'none', 'reps', [
    'Step forward and lower until both knees are about 90 degrees.',
    'Push through the front heel and step into the next lunge.',
    'Keep your torso upright.',
  ], secondary: ['glutes']),
  ExerciseDef('dumbbell_lunge', 'Dumbbell Lunges', 'quads', 'dumbbell',
      'weight_reps', [
    'Hold dumbbells at your sides.',
    'Step forward into a lunge, then push back to standing.',
    'Alternate legs.',
  ], secondary: ['glutes']),
  ExerciseDef('bulgarian_split_squat', 'Bulgarian Split Squat', 'quads',
      'bench', 'weight_reps', [
    'Rest the top of your back foot on a bench.',
    'Lower straight down on the front leg.',
    'Drive up through the front heel.',
  ], secondary: ['glutes']),
  ExerciseDef('step_up', 'Step-Ups', 'quads', 'step', 'reps', [
    'Place one foot fully on a step or sturdy box.',
    'Exhale and drive up until standing on the step.',
    'Inhale and step down with control.',
  ], secondary: ['glutes']),
  ExerciseDef('glute_bridge', 'Glute Bridge', 'glutes', 'none', 'reps', [
    'Lie on your back, knees bent, feet flat.',
    'Exhale and lift your hips, squeezing your glutes.',
    'Inhale and lower slowly.',
  ], secondary: ['hamstrings']),
  ExerciseDef('hip_thrust', 'Barbell Hip Thrust', 'glutes', 'barbell',
      'weight_reps', [
    'Sit with your upper back against a bench and the bar over your hips.',
    'Drive your hips up until your body is flat from shoulders to knees.',
    'Pause and squeeze, then lower.',
  ], secondary: ['hamstrings']),
  ExerciseDef('side_leg_raise', 'Side-Lying Leg Raise', 'abductors', 'none',
      'reps', [
    'Lie on your side with legs stacked.',
    'Exhale and lift the top leg, toes facing forward.',
    'Inhale and lower slowly.',
  ], secondary: ['glutes']),
  ExerciseDef('glute_kickback', 'Standing Glute Kickback', 'glutes', 'none',
      'reps', [
    'Stand holding a wall or chair.',
    'Kick one leg straight back, squeezing the glute.',
    'Return without arching your back.',
  ]),
  ExerciseDef('thigh_squeeze', 'Thigh Squeeze', 'adductors', 'block', 'time', [
    'Sit or lie with a block or pillow between your knees.',
    'Exhale and squeeze your knees together.',
    'Hold the squeeze, breathing steadily.',
  ]),
  ExerciseDef('hip_abduction_machine', 'Hip Abduction Machine', 'abductors',
      'machine', 'weight_reps', [
    'Sit with the pads against the outside of your knees.',
    'Push your knees outward.',
    'Return slowly.',
  ], secondary: ['glutes']),
  ExerciseDef('hip_adduction_machine', 'Hip Adduction Machine', 'adductors',
      'machine', 'weight_reps', [
    'Sit with the pads against the inside of your knees.',
    'Squeeze your legs together.',
    'Open slowly.',
  ]),
  ExerciseDef('calf_raise', 'Standing Calf Raise', 'calves', 'none', 'reps', [
    'Stand on the balls of your feet, holding a wall for balance.',
    'Rise as high as you can.',
    'Lower your heels slowly.',
  ]),
  ExerciseDef('seated_calf_raise', 'Seated Calf Raise', 'calves', 'machine',
      'weight_reps', [
    'Sit with the pad on your lower thighs.',
    'Raise your heels as high as possible.',
    'Lower slowly into a stretch.',
  ]),
  ExerciseDef('mini_squat_squeeze', 'Glute Squeeze + Mini Squat', 'glutes',
      'none', 'reps', [
    'Stand with feet hip-width apart.',
    'Dip into a small squat.',
    'Stand and squeeze your glutes hard at the top.',
  ], secondary: ['quads']),
  ExerciseDef('kettlebell_swing', 'Kettlebell Swing', 'glutes', 'kettlebell',
      'weight_reps', [
    'Hinge and hike the kettlebell back between your legs.',
    'Snap your hips forward to swing it to chest height.',
    'Let it fall back into the next hinge.',
  ], secondary: ['hamstrings', 'full_body']),

  // ----------------------------------------------------------- Upper body
  ExerciseDef('push_up', 'Push-Ups', 'chest', 'none', 'reps', [
    'Start in a high plank, hands slightly wider than shoulders.',
    'Inhale and lower your chest toward the floor.',
    'Exhale and push back up, body in a straight line.',
  ], secondary: ['triceps', 'shoulders']),
  ExerciseDef('knee_push_up', 'Modified (Knee) Push-Ups', 'chest', 'none',
      'reps', [
    'Start on hands and knees, hands under shoulders.',
    'Inhale and lower your chest.',
    'Exhale and push back up.',
  ], secondary: ['triceps', 'shoulders']),
  ExerciseDef('wall_push_up', 'Wall Push-Ups', 'chest', 'wall', 'reps', [
    'Place hands on a wall at shoulder height.',
    'Bend your elbows to bring your chest toward the wall.',
    'Push back to straight arms.',
  ], secondary: ['triceps']),
  ExerciseDef('bench_press', 'Barbell Bench Press', 'chest', 'barbell',
      'weight_reps', [
    'Lie on the bench, eyes under the bar, feet planted.',
    'Lower the bar to your mid-chest.',
    'Press up and slightly back.',
  ], secondary: ['triceps', 'shoulders']),
  ExerciseDef('dumbbell_bench_press', 'Dumbbell Bench Press', 'chest',
      'dumbbell', 'weight_reps', [
    'Lie on a bench holding dumbbells over your chest.',
    'Lower them to the sides of your chest.',
    'Press back up.',
  ], secondary: ['triceps', 'shoulders']),
  ExerciseDef('incline_dumbbell_press', 'Incline Dumbbell Press', 'chest',
      'dumbbell', 'weight_reps', [
    'Set the bench to about 30 degrees.',
    'Lower the dumbbells to your upper chest.',
    'Press up over your shoulders.',
  ], secondary: ['shoulders', 'triceps']),
  ExerciseDef('chest_press_machine', 'Chest Press Machine', 'chest', 'machine',
      'weight_reps', [
    'Adjust the seat so the handles are at mid-chest.',
    'Press forward until your arms are nearly straight.',
    'Return slowly.',
  ], secondary: ['triceps']),
  ExerciseDef('chest_fly', 'Dumbbell Chest Fly', 'chest', 'dumbbell',
      'weight_reps', [
    'Lie on a bench with dumbbells above your chest, elbows soft.',
    'Open your arms in a wide arc.',
    'Bring them back together as if hugging a tree.',
  ]),
  ExerciseDef('cable_crossover', 'Cable Crossover', 'chest', 'cable',
      'weight_reps', [
    'Stand between two high pulleys with a handle in each hand.',
    'Bring your hands down and together in front of you.',
    'Return slowly with soft elbows.',
  ]),
  ExerciseDef('pull_up', 'Pull-Ups', 'lats', 'pullup_bar', 'reps', [
    'Hang with hands slightly wider than shoulders.',
    'Pull your chest toward the bar.',
    'Lower to straight arms with control.',
  ], secondary: ['biceps', 'upper_back']),
  ExerciseDef('lat_pulldown', 'Lat Pulldown', 'lats', 'cable', 'weight_reps',
      [
    'Grip the bar wide and sit with thighs secured.',
    'Pull the bar to your upper chest, elbows down and back.',
    'Let it rise slowly.',
  ], secondary: ['biceps']),
  ExerciseDef('seated_cable_row', 'Seated Cable Row', 'upper_back', 'cable',
      'weight_reps', [
    'Sit tall with feet on the platform.',
    'Pull the handle to your stomach, squeezing your shoulder blades.',
    'Extend your arms slowly.',
  ], secondary: ['lats', 'biceps']),
  ExerciseDef('band_row', 'Resistance Band Row', 'upper_back', 'band',
      'reps', [
    'Anchor the band at chest height or loop it around your feet.',
    'Exhale and pull your elbows back.',
    'Inhale and release slowly.',
  ], secondary: ['lats', 'biceps']),
  ExerciseDef('dumbbell_row', 'One-Arm Dumbbell Row', 'lats', 'dumbbell',
      'weight_reps', [
    'Support one knee and hand on a bench.',
    'Row the dumbbell toward your hip.',
    'Lower until your arm is straight.',
  ], secondary: ['upper_back', 'biceps']),
  ExerciseDef('barbell_row', 'Bent-Over Barbell Row', 'upper_back', 'barbell',
      'weight_reps', [
    'Hinge forward with a flat back, bar hanging at your knees.',
    'Row the bar to your lower ribs.',
    'Lower with control.',
  ], secondary: ['lats', 'biceps', 'lower_back']),
  ExerciseDef('face_pull', 'Face Pull', 'rear_delts', 'cable', 'weight_reps', [
    'Set a rope at face height.',
    'Pull toward your face, hands finishing beside your ears.',
    'Return slowly.',
  ], secondary: ['upper_back']),
  ExerciseDef('band_pull_apart', 'Band Pull-Apart', 'rear_delts', 'band',
      'reps', [
    'Hold a band in front of you at shoulder height.',
    'Pull it apart until it touches your chest.',
    'Return slowly.',
  ], secondary: ['upper_back']),
  ExerciseDef('back_extension', 'Back Extension', 'lower_back', 'machine',
      'reps', [
    'Set up on a hyperextension bench with hips on the pad.',
    'Lower your torso, then raise it to a straight line.',
    'Avoid over-arching at the top.',
  ], secondary: ['glutes', 'hamstrings']),
  ExerciseDef('shoulder_press_db', 'Dumbbell Shoulder Press', 'shoulders',
      'dumbbell', 'weight_reps', [
    'Hold dumbbells at shoulder height, palms forward.',
    'Exhale and press them overhead.',
    'Inhale and lower to your shoulders.',
  ], secondary: ['triceps']),
  ExerciseDef('overhead_press', 'Barbell Overhead Press', 'shoulders',
      'barbell', 'weight_reps', [
    'Hold the bar at your collarbones.',
    'Brace and press it straight overhead.',
    'Lower back to your collarbones.',
  ], secondary: ['triceps', 'abs']),
  ExerciseDef('shoulder_press_machine', 'Shoulder Press Machine', 'shoulders',
      'machine', 'weight_reps', [
    'Sit with handles at shoulder height.',
    'Press up until arms are nearly straight.',
    'Lower slowly.',
  ], secondary: ['triceps']),
  ExerciseDef('lateral_raise', 'Lateral Raise', 'shoulders', 'dumbbell',
      'weight_reps', [
    'Hold dumbbells at your sides.',
    'Raise them out to shoulder height, elbows soft.',
    'Lower slowly.',
  ]),
  ExerciseDef('front_raise', 'Front Raise', 'shoulders', 'dumbbell',
      'weight_reps', [
    'Hold dumbbells in front of your thighs.',
    'Raise them forward to shoulder height.',
    'Lower slowly.',
  ]),
  ExerciseDef('rear_delt_fly', 'Rear Delt Fly', 'rear_delts', 'dumbbell',
      'weight_reps', [
    'Hinge forward with dumbbells hanging below you.',
    'Raise them out to the sides, squeezing your upper back.',
    'Lower slowly.',
  ], secondary: ['upper_back']),
  ExerciseDef('arm_raises', 'Overhead Arm Raises', 'shoulders', 'none', 'reps',
      [
    'Stand tall with arms by your sides.',
    'Raise your arms overhead.',
    'Lower slowly back down.',
  ]),
  ExerciseDef('shrug', 'Dumbbell Shrug', 'traps', 'dumbbell', 'weight_reps', [
    'Hold dumbbells at your sides.',
    'Lift your shoulders straight up toward your ears.',
    'Pause, then lower.',
  ]),
  ExerciseDef('bicep_curl', 'Dumbbell Bicep Curl', 'biceps', 'dumbbell',
      'weight_reps', [
    'Hold dumbbells at your sides, palms forward.',
    'Exhale and curl them toward your shoulders.',
    'Inhale and lower slowly, keeping elbows still.',
  ], secondary: ['forearms']),
  ExerciseDef('hammer_curl', 'Hammer Curl', 'biceps', 'dumbbell',
      'weight_reps', [
    'Hold dumbbells with palms facing each other.',
    'Curl them up without rotating your wrists.',
    'Lower slowly.',
  ], secondary: ['forearms']),
  ExerciseDef('barbell_curl', 'Barbell Curl', 'biceps', 'barbell',
      'weight_reps', [
    'Hold the bar at your thighs, palms forward.',
    'Curl it to your shoulders, elbows at your sides.',
    'Lower slowly.',
  ], secondary: ['forearms']),
  ExerciseDef('band_curl', 'Resistance Band Curl', 'biceps', 'band', 'reps', [
    'Stand on the band holding an end in each hand.',
    'Curl your hands toward your shoulders.',
    'Lower slowly.',
  ]),
  ExerciseDef('tricep_dip', 'Chair Tricep Dips', 'triceps', 'chair', 'reps', [
    'Sit on the edge of a sturdy chair, hands beside your hips.',
    'Slide off and bend your elbows to lower your body.',
    'Exhale and push back up.',
  ], secondary: ['chest', 'shoulders']),
  ExerciseDef('tricep_pushdown', 'Cable Tricep Pushdown', 'triceps', 'cable',
      'weight_reps', [
    'Hold a bar or rope at a high pulley, elbows at your sides.',
    'Push down until your arms are straight.',
    'Return slowly.',
  ]),
  ExerciseDef('overhead_tricep_extension', 'Overhead Tricep Extension',
      'triceps', 'dumbbell', 'weight_reps', [
    'Hold one dumbbell overhead with both hands.',
    'Lower it behind your head by bending your elbows.',
    'Straighten your arms to lift it back.',
  ]),
  ExerciseDef('wrist_curl', 'Wrist Curl', 'forearms', 'dumbbell',
      'weight_reps', [
    'Rest your forearms on your thighs, palms up.',
    'Curl the weights up with your wrists only.',
    'Lower slowly.',
  ]),
  ExerciseDef('shoulder_circles', 'Shoulder Circles', 'shoulders', 'none',
      'reps', [
    'Stand tall with arms relaxed.',
    'Roll your shoulders forward in slow circles.',
    'Reverse direction.',
  ], secondary: ['mobility']),

  // ---------------------------------------------------------------- Cardio
  ExerciseDef('elliptical', 'Elliptical', 'cardio', 'elliptical',
      'distance_time', [
    'Step on and start at an easy pace.',
    'Use the handles to involve your arms.',
    'Adjust resistance for intervals.',
  ], secondary: ['full_body']),
  ExerciseDef('treadmill', 'Treadmill', 'cardio', 'treadmill',
      'distance_time', [
    'Start walking slowly to warm up.',
    'Increase to your target pace or incline.',
    'Finish with a few easy minutes.',
  ]),
  ExerciseDef('stationary_bike', 'Exercise Bike', 'cardio', 'bike',
      'distance_time', [
    'Set the seat so your knee is slightly bent at the bottom.',
    'Pedal at a steady rhythm.',
    'Raise resistance for harder intervals.',
  ]),
  ExerciseDef('brisk_walk', 'Brisk Walk', 'cardio', 'none', 'distance_time', [
    'Walk at a pace where talking takes some effort.',
    'Swing your arms naturally.',
    'Keep your posture tall.',
  ]),
  ExerciseDef('skipping', 'Skipping', 'cardio', 'rope', 'time', [
    'Turn the rope with your wrists, not your arms.',
    'Land softly on the balls of your feet.',
    'Keep your core engaged and breathe steadily.',
  ], secondary: ['calves']),
  ExerciseDef('high_knees', 'High Knees', 'cardio', 'none', 'time', [
    'Run in place, driving your knees to hip height.',
    'Pump your arms.',
    'Stay light on your feet.',
  ]),
  ExerciseDef('burpee', 'Burpees', 'full_body', 'none', 'reps', [
    'Squat and place your hands on the floor.',
    'Jump your feet back to a plank, then forward again.',
    'Stand and jump with arms overhead.',
  ], secondary: ['cardio']),
];
