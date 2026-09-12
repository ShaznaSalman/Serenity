/// Yoga poses and the user's own sessions.
///
/// Instructions for poses in the user's yoga plan come from that plan;
/// the extra poses (for the session builder) are written for Serenity.
library;

const yogaFocusLabels = <String, String>{
  'hips': 'Hips',
  'lower_back': 'Lower back',
  'hamstrings': 'Hamstrings',
  'shoulders': 'Shoulders & neck',
  'core': 'Core',
  'backbend': 'Spine & chest',
  'legs': 'Legs',
  'balance': 'Balance',
  'relax': 'Calm & sleep',
};

const yogaStyleLabels = <String, String>{
  'vinyasa': 'Vinyasa',
  'hatha': 'Hatha',
  'yin': 'Yin',
  'restorative': 'Restorative',
};

/// Where a pose fits in a session.
enum PoseRole { centering, warmup, standing, floor, cooldown, rest, face, breath }

class YogaPose {
  const YogaPose(
    this.key,
    this.name,
    this.role,
    this.steps, {
    this.sanskrit,
    this.breath,
    this.focus = const {},
    this.intensity = 1,
    this.sided = false,
    this.yin = false,
  });
  final String key;
  final String name;
  final String? sanskrit;
  final PoseRole role;
  final List<String> steps;

  /// Short breathing cue, spoken by the voice guide.
  final String? breath;
  final Set<String> focus;

  /// 1 gentle … 3 strong.
  final int intensity;

  /// Done once per side.
  final bool sided;

  /// Suitable for long, passive floor holds (Yin / Restorative).
  final bool yin;
}

const yogaPoses = <YogaPose>[
  // -------------------------------------------------------------- Centering
  YogaPose('easy_seat', 'Easy Seat', PoseRole.centering, [
    'Sit cross-legged on a cushion so your knees are lower than your hips.',
    'Lengthen your spine and rest your hands on your knees.',
    'Close your eyes and let your breath slow down.',
  ], sanskrit: 'Sukhasana', breath: 'Breathe slowly through your nose.',
      focus: {'relax'}, yin: true),
  YogaPose('prayer_pose', 'Prayer Pose', PoseRole.centering, [
    'Stand straight with your feet together.',
    'Bring your palms together at your chest.',
    'Keep your breathing normal and relaxed.',
  ], sanskrit: 'Pranamasana', breath: 'Breathe normally.', focus: {'relax'}),
  YogaPose('mountain', 'Mountain Pose', PoseRole.centering, [
    'Stand tall with feet hip-width apart, weight even.',
    'Relax your shoulders down, arms by your sides.',
    'Lift through the crown of your head.',
  ], sanskrit: 'Tadasana', breath: 'Breathe evenly.', focus: {'balance'}),

  // -------------------------------------------------------------- Warm-up
  YogaPose('cat_cow', 'Cat–Cow', PoseRole.warmup, [
    'Come onto all fours.',
    'Inhale and arch your back, lifting your head (cow).',
    'Exhale and round your spine, tucking your chin (cat). Repeat slowly.',
  ], sanskrit: 'Marjaryasana–Bitilasana',
      breath: 'Inhale to arch, exhale to round.',
      focus: {'lower_back', 'backbend'}),
  YogaPose('raised_arms', 'Raised Arms Pose', PoseRole.warmup, [
    'Stand straight.',
    'Inhale and stretch both arms overhead, bending slightly backward.',
    'Keep your legs strong and your neck long.',
  ], sanskrit: 'Hastauttanasana', breath: 'Inhale as you reach up.',
      focus: {'shoulders', 'backbend'}),
  YogaPose('standing_forward_bend', 'Standing Forward Bend', PoseRole.warmup, [
    'From standing, exhale and fold forward from the hips.',
    'Reach your hands toward your toes or the floor.',
    'Bend your knees as much as you need.',
  ], sanskrit: 'Padahastasana', breath: 'Exhale as you fold.',
      focus: {'hamstrings', 'lower_back'}),
  YogaPose('equestrian', 'Equestrian Pose', PoseRole.warmup, [
    'Step one leg back, lowering the knee.',
    'Bend the front knee over the ankle.',
    'Lift your chest and look forward.',
  ], sanskrit: 'Ashwa Sanchalanasana', breath: 'Inhale and lift your chest.',
      focus: {'hips', 'legs'}, sided: true),
  YogaPose('downward_dog', 'Downward Dog', PoseRole.warmup, [
    'From all fours, tuck your toes and lift your hips into an inverted V.',
    'Press your hands down and lengthen your spine.',
    'Let your heels sink toward the floor.',
  ], sanskrit: 'Adho Mukha Svanasana', breath: 'Take long, deep breaths.',
      focus: {'hamstrings', 'shoulders'}, intensity: 2),
  YogaPose('puppy', 'Puppy Pose', PoseRole.warmup, [
    'From all fours, walk your hands forward.',
    'Keep your hips over your knees and lower your chest.',
    'Rest your forehead down and let your shoulders open.',
  ], sanskrit: 'Uttana Shishosana', breath: 'Breathe into your upper back.',
      focus: {'shoulders', 'backbend'}),
  YogaPose('low_lunge', 'Low Lunge', PoseRole.warmup, [
    'Step one foot forward between your hands, back knee down.',
    'Sink your hips forward and down.',
    'Lift your chest; raise your arms if it feels good.',
  ], sanskrit: 'Anjaneyasana', breath: 'Exhale to sink a little deeper.',
      focus: {'hips', 'legs'}, sided: true),
  YogaPose('thread_needle', 'Thread the Needle', PoseRole.warmup, [
    'From all fours, slide one arm under the other, palm up.',
    'Rest that shoulder and the side of your head down.',
    'Keep your hips over your knees.',
  ], breath: 'Breathe into the back of your shoulder.',
      focus: {'shoulders'}, sided: true),

  // -------------------------------------------------------------- Standing
  YogaPose('chair', 'Chair Pose', PoseRole.standing, [
    'Bend your knees as if sitting in a chair.',
    'Inhale and raise your arms overhead.',
    'Keep your weight in your heels.',
  ], sanskrit: 'Utkatasana', breath: 'Steady breaths; stay strong.',
      focus: {'legs', 'core'}, intensity: 2),
  YogaPose('warrior_1', 'Warrior I', PoseRole.standing, [
    'Lunge forward with your arms overhead.',
    'Square your hips toward the front.',
    'Inhale to lift, exhale to sink.',
  ], sanskrit: 'Virabhadrasana I', breath: 'Inhale lift, exhale sink.',
      focus: {'legs', 'hips'}, intensity: 2, sided: true),
  YogaPose('warrior_2', 'Warrior II', PoseRole.standing, [
    'From Warrior I, open your hips to the side.',
    'Stretch your arms wide and look over the front hand.',
    'Exhale and sink into the front knee.',
  ], sanskrit: 'Virabhadrasana II', breath: 'Exhale and sink.',
      focus: {'legs', 'hips'}, intensity: 2, sided: true),
  YogaPose('extended_side_angle', 'Extended Side Angle', PoseRole.standing, [
    'Bend your front knee deeply.',
    'Rest your forearm on the thigh and reach the other arm overhead.',
    'Make one long diagonal line from back heel to fingertips.',
  ], sanskrit: 'Utthita Parsvakonasana',
      breath: 'Inhale lengthen, exhale deepen.',
      focus: {'legs', 'hips', 'core'}, intensity: 2, sided: true),
  YogaPose('triangle', 'Triangle Pose', PoseRole.standing, [
    'With straight legs, reach forward over the front leg.',
    'Tilt sideways, hand to shin or floor, other arm up.',
    'Keep both sides of your waist long.',
  ], sanskrit: 'Trikonasana', breath: 'Inhale stretch, exhale deepen.',
      focus: {'hamstrings', 'hips'}, intensity: 2, sided: true),
  YogaPose('crescent_lunge', 'Crescent Lunge', PoseRole.standing, [
    'Step one leg back with the heel lifted.',
    'Bend the front knee deeply and lift your arms overhead.',
    'Hold, then switch sides.',
  ], sanskrit: 'Ashta Chandrasana', breath: 'Inhale and lift your arms.',
      focus: {'legs', 'hips', 'balance'}, intensity: 2, sided: true),
  YogaPose('tree', 'Tree Pose', PoseRole.standing, [
    'Stand on one leg.',
    'Place the other foot on your inner thigh or calf, never the knee.',
    'Raise your palms overhead and breathe normally.',
  ], sanskrit: 'Vrikshasana', breath: 'Breathe normally; fix your gaze.',
      focus: {'balance', 'legs'}, sided: true),
  YogaPose('warrior_3', 'Warrior III', PoseRole.standing, [
    'Hinge forward from the hips.',
    'Lift one leg straight back, arms reaching forward.',
    'Balance and breathe steadily.',
  ], sanskrit: 'Virabhadrasana III', breath: 'Breathe steadily.',
      focus: {'balance', 'legs', 'core'}, intensity: 3, sided: true),
  YogaPose('garland', 'Garland Pose', PoseRole.standing, [
    'Squat low with your feet close together.',
    'Press your palms together at your chest.',
    'Use your elbows to gently press your knees apart.',
  ], sanskrit: 'Malasana', breath: 'Breathe into your hips.',
      focus: {'hips'}, intensity: 2),
  YogaPose('plank', 'Plank Pose', PoseRole.standing, [
    'Make a straight line from head to heels on palms and toes.',
    'Engage your core.',
    'Breathe normally.',
  ], sanskrit: 'Phalakasana', breath: 'Breathe normally; stay strong.',
      focus: {'core', 'shoulders'}, intensity: 2),
  YogaPose('side_plank', 'Side Plank', PoseRole.standing, [
    'Balance on one hand and the outer edge of your foot.',
    'Keep your body in a straight diagonal line.',
    'Hold, then switch sides.',
  ], sanskrit: 'Vasisthasana', breath: 'Steady breaths.',
      focus: {'core', 'balance'}, intensity: 3, sided: true),
  YogaPose('low_plank', 'Low Plank', PoseRole.standing, [
    'From Plank, exhale and lower halfway down.',
    'Hug your elbows into your ribs.',
    'Hold briefly, then move into Cobra.',
  ], sanskrit: 'Chaturanga Dandasana', breath: 'Exhale as you lower.',
      focus: {'core', 'shoulders'}, intensity: 3),
  YogaPose('eight_limbed', 'Eight-Limbed Pose', PoseRole.standing, [
    'From plank, lower your knees, chest and chin to the floor.',
    'Keep your hips slightly lifted.',
    'Elbows stay close to your body.',
  ], sanskrit: 'Ashtanga Namaskara', breath: 'Exhale as you lower.',
      focus: {'shoulders'}, intensity: 2),
  YogaPose('standing_side_stretch', 'Standing Side Stretch', PoseRole.standing,
      [
    'Stand tall and reach both arms overhead.',
    'Hold one wrist and lean gently to the side.',
    'Keep both feet grounded.',
  ], breath: 'Breathe into the stretched side.',
      focus: {'shoulders', 'core'}, sided: true),

  // ------------------------------------------------------------ Floor work
  YogaPose('cobra', 'Cobra Pose', PoseRole.floor, [
    'Lie on your stomach, hands under your shoulders.',
    'Inhale and lift your chest.',
    'Keep your shoulders relaxed. Skip if you have back pain.',
  ], sanskrit: 'Bhujangasana', breath: 'Inhale and lift.',
      focus: {'backbend', 'lower_back'}),
  YogaPose('sphinx', 'Sphinx Pose', PoseRole.floor, [
    'Lie on your stomach, forearms down, elbows under shoulders.',
    'Let your lower back soften.',
    'Keep your neck long.',
  ], sanskrit: 'Salamba Bhujangasana', breath: 'Breathe into your belly.',
      focus: {'backbend', 'lower_back'}, yin: true),
  YogaPose('bow', 'Bow Pose', PoseRole.floor, [
    'Lie on your stomach and hold your ankles.',
    'Inhale and lift your chest and thighs off the floor.',
    'Hold, rest, and repeat.',
  ], sanskrit: 'Dhanurasana', breath: 'Inhale to lift.',
      focus: {'backbend', 'shoulders'}, intensity: 3),
  YogaPose('dolphin', 'Dolphin Pose', PoseRole.floor, [
    'With forearms on the floor, lift your hips into an inverted V.',
    'Keep your shoulders away from your ears.',
    'Breathe deeply.',
  ], breath: 'Breathe deeply.', focus: {'shoulders', 'core'}, intensity: 2),
  YogaPose('camel', 'Camel Pose', PoseRole.floor, [
    'Kneel with hips over knees.',
    'Reach your hands back to your heels and lift your chest.',
    'Keep your neck relaxed; don’t collapse the lower back.',
  ], sanskrit: 'Ustrasana', breath: 'Inhale and lift the chest.',
      focus: {'backbend'}, intensity: 3),
  YogaPose('boat', 'Boat Pose', PoseRole.floor, [
    'Balance on your sit bones.',
    'Lift your legs and torso into a V.',
    'Keep your spine straight and breathe normally.',
  ], sanskrit: 'Navasana', breath: 'Breathe normally.',
      focus: {'core', 'balance'}, intensity: 3),
  YogaPose('seated_forward_bend', 'Seated Forward Bend', PoseRole.floor, [
    'Sit with your legs extended.',
    'Inhale and lengthen your spine.',
    'Exhale and fold forward.',
  ], sanskrit: 'Paschimottanasana', breath: 'Inhale lengthen, exhale fold.',
      focus: {'hamstrings', 'lower_back', 'relax'}, yin: true),
  YogaPose('butterfly', 'Butterfly', PoseRole.floor, [
    'Sit with the soles of your feet together, knees wide.',
    'Hold your feet and sit tall.',
    'Fold forward gently if it feels good.',
  ], sanskrit: 'Baddha Konasana', breath: 'Let each exhale soften the hips.',
      focus: {'hips'}, yin: true),
  YogaPose('pigeon', 'Sleeping Pigeon', PoseRole.floor, [
    'From all fours, bring one knee behind the same wrist.',
    'Slide the other leg straight back.',
    'Fold forward over the front leg.',
  ], sanskrit: 'Eka Pada Rajakapotasana', breath: 'Breathe into the outer hip.',
      focus: {'hips'}, intensity: 2, sided: true, yin: true),
  YogaPose('seated_side_bend', 'Seated Side Bend', PoseRole.floor, [
    'Sit cross-legged.',
    'Place one hand down and reach the other arm over your head.',
    'Keep both sit bones grounded.',
  ], breath: 'Breathe into your side ribs.',
      focus: {'shoulders', 'core'}, sided: true),

  // ------------------------------------------------------------- Cool-down
  YogaPose('bridge', 'Bridge Pose', PoseRole.cooldown, [
    'Lie on your back, knees bent, feet flat.',
    'Inhale and lift your hips; tuck your shoulders under.',
    'Hold for 5–7 breaths.',
  ], sanskrit: 'Setu Bandhasana', breath: 'Inhale to lift.',
      focus: {'backbend', 'legs', 'lower_back'}),
  YogaPose('wind_relieving', 'Wind-Relieving Pose', PoseRole.cooldown, [
    'Lie on your back.',
    'Hug one knee to your chest.',
    'Exhale and press down gently. Switch sides.',
  ], sanskrit: 'Pavanamuktasana', breath: 'Exhale and hug in.',
      focus: {'lower_back', 'hips'}, sided: true),
  YogaPose('supine_twist', 'Supine Twist', PoseRole.cooldown, [
    'Lie on your back and draw one knee across your body.',
    'Open your arms into a T.',
    'Twist gently, then switch.',
  ], sanskrit: 'Supta Matsyendrasana', breath: 'Exhale to soften into the twist.',
      focus: {'lower_back', 'relax'}, sided: true, yin: true),
  YogaPose('happy_baby', 'Happy Baby', PoseRole.cooldown, [
    'Lie on your back and hold the outsides of your feet.',
    'Draw your knees toward your armpits.',
    'Rock gently side to side.',
  ], sanskrit: 'Ananda Balasana', breath: 'Breathe slowly.',
      focus: {'hips', 'lower_back'}, yin: true),
  YogaPose('reclined_butterfly', 'Reclined Butterfly', PoseRole.cooldown, [
    'Lie back with the soles of your feet together, knees wide.',
    'Support your knees with pillows if you like.',
    'Rest your hands on your belly.',
  ], sanskrit: 'Supta Baddha Konasana', breath: 'Feel your belly rise and fall.',
      focus: {'hips', 'relax'}, yin: true),
  YogaPose('childs_pose', "Child's Pose", PoseRole.cooldown, [
    'Sit back on your heels, knees wide.',
    'Stretch your arms forward, forehead to the floor.',
    'Breathe deeply to release your lower back.',
  ], sanskrit: 'Balasana', breath: 'Breathe deeply into your back.',
      focus: {'lower_back', 'relax'}, yin: true),
  YogaPose('legs_up_wall', 'Legs Up the Wall', PoseRole.cooldown, [
    'Lie close to a wall and rest your legs up on it.',
    'Arms by your sides.',
    'Breathe slowly to calm your nervous system.',
  ], sanskrit: 'Viparita Karani', breath: 'Breathe slowly.',
      focus: {'relax', 'hamstrings'}, yin: true),

  // ----------------------------------------------------------------- Rest
  YogaPose('corpse', 'Corpse Pose', PoseRole.rest, [
    'Lie still on your back, arms and legs relaxed.',
    'Let your breath be natural.',
    'Stay here for full relaxation.',
  ], sanskrit: 'Savasana', breath: 'Let your breath be natural.',
      focus: {'relax'}, yin: true),

  // ------------------------------------------------------------ Breathing
  YogaPose('box_breathing', 'Box Breathing', PoseRole.breath, [
    'Sit or lie comfortably.',
    'Inhale for 4 seconds, hold for 4.',
    'Exhale for 4 seconds, hold for 4. Repeat.',
  ], breath: 'In 4, hold 4, out 4, hold 4.', focus: {'relax'}),

  // ---------------------------------------------------------------- Face
  YogaPose('cheek_puff', 'Cheek Puff', PoseRole.face, [
    'Puff one cheek and hold for 5 seconds.',
    'Switch to the other cheek.',
    'Inhale to puff, exhale slowly.',
  ], breath: 'Inhale to puff, exhale slowly.'),
  YogaPose('fish_face', 'Fish Face', PoseRole.face, [
    'Suck your cheeks in and try to smile.',
    'Hold for 5 seconds.',
    'Relax and repeat.',
  ], breath: 'Inhale and hold, exhale to relax.'),
  YogaPose('tongue_stretch', 'Tongue Stretch', PoseRole.face, [
    'Stick your tongue out and look up.',
    'Hold the stretch for 10 seconds.',
    'Relax and repeat.',
  ], breath: 'Inhale and hold, exhale to relax.'),
  YogaPose('kiss_the_sky', 'Kiss the Sky', PoseRole.face, [
    'Tilt your head back.',
    'Pucker your lips toward the ceiling.',
    'Hold for 5–10 seconds.',
  ], breath: 'Inhale as you pucker, exhale to relax.'),
  YogaPose('forehead_smoother', 'Forehead Smoother', PoseRole.face, [
    'Place your fingertips on your forehead.',
    'Gently stretch the skin outward.',
    'Hold, then release.',
  ], breath: 'Inhale and hold, exhale to relax.'),
  YogaPose('jaw_release', 'Jaw Release', PoseRole.face, [
    'Move your jaw slowly to one side.',
    'Then slowly to the other side.',
    'Keep your face relaxed.',
  ], breath: 'Inhale right, exhale left.'),
  YogaPose('nose_shortener', 'Nose Shortener', PoseRole.face, [
    'Press the tip of your nose gently with a finger.',
    'Flare your nostrils as you breathe.',
    'Release and repeat.',
  ], breath: 'Inhale, then exhale as you flare.'),
];

final yogaPoseByKey = {for (final p in yogaPoses) p.key: p};

// ------------------------------------------------------------------ Flows

/// One timed step of a session. [side] is 'right', 'left' or null.
class FlowStep {
  const FlowStep(this.pose, this.seconds, {this.side, this.note});
  final String pose;
  final int seconds;
  final String? side;
  final String? note;

  Map<String, Object?> toJson() =>
      {'p': pose, 's': seconds, if (side != null) 'd': side, if (note != null) 'n': note};

  static FlowStep fromJson(Map<String, Object?> j) => FlowStep(
      j['p']! as String, j['s']! as int,
      side: j['d'] as String?, note: j['n'] as String?);
}

class YogaFlow {
  const YogaFlow(this.key, this.name, this.description, this.steps,
      {this.style = 'hatha'});
  final String key;
  final String name;
  final String description;
  final String style;
  final List<FlowStep> steps;

  int get seconds => steps.fold(0, (s, x) => s + x.seconds);
}

/// Expands a sided pose into right then left steps.
List<FlowStep> bothSides(String pose, int secondsEach, {String? note}) => [
      FlowStep(pose, secondsEach, side: 'right', note: note),
      FlowStep(pose, secondsEach, side: 'left', note: note),
    ];

/// About how long one slow yoga breath takes (≈4 s in, 4 s out). Chosen so
/// the main flow lands in the 30–40 minutes the user's plan describes.
const secondsPerBreath = 8;

List<FlowStep> _sunSalutationRound(int round) => [
      FlowStep('prayer_pose', 5, note: 'Round $round of 5'),
      const FlowStep('raised_arms', 5),
      const FlowStep('standing_forward_bend', 5),
      const FlowStep('equestrian', 5, note: 'Right leg back, left knee bent'),
      const FlowStep('plank', 5, note: 'Both legs back; hold the breath'),
      const FlowStep('eight_limbed', 5),
      const FlowStep('cobra', 5),
      const FlowStep('downward_dog', 5),
      const FlowStep('equestrian', 5, note: 'Right leg forward'),
      const FlowStep('standing_forward_bend', 5,
          note: 'Bring the other leg forward'),
      const FlowStep('raised_arms', 5),
      const FlowStep('prayer_pose', 5, note: 'Back to prayer pose'),
    ];

/// The user's own sessions, from their yoga plan.
final myYogaFlows = <YogaFlow>[
  YogaFlow(
    'sun_salutation',
    'Sun Salutation × 5',
    'Five rounds of the 12-pose flow every morning, on an empty stomach, '
        'ideally before cinnamon tea.',
    [for (var r = 1; r <= 5; r++) ..._sunSalutationRound(r)],
    style: 'vinyasa',
  ),
  YogaFlow(
    'main_flow',
    'Main yoga flow',
    'The full 28-pose morning or evening practice, about 35 minutes.',
    [
      const FlowStep('prayer_pose', 5 * secondsPerBreath),
      const FlowStep('raised_arms', 5 * secondsPerBreath),
      ...bothSides('tree', 5 * secondsPerBreath),
      const FlowStep('chair', 10 * secondsPerBreath),
      ...bothSides('warrior_1', 5 * secondsPerBreath),
      ...bothSides('warrior_2', 5 * secondsPerBreath),
      ...bothSides('extended_side_angle', 5 * secondsPerBreath),
      ...bothSides('triangle', 5 * secondsPerBreath),
      ...bothSides('crescent_lunge', 5 * secondsPerBreath),
      ...bothSides('warrior_3', 5 * secondsPerBreath),
      const FlowStep('garland', 10 * secondsPerBreath),
      const FlowStep('plank', 40, note: 'Hold 20–40 seconds'),
      ...bothSides('side_plank', 5 * secondsPerBreath),
      const FlowStep('low_plank', 5 * secondsPerBreath,
          note: 'Hold briefly, then move into Cobra'),
      const FlowStep('cobra', 10 * secondsPerBreath),
      const FlowStep('bow', 20, note: 'Round 1 of 3'),
      const FlowStep('bow', 20, note: 'Round 2 of 3'),
      const FlowStep('bow', 20, note: 'Round 3 of 3'),
      const FlowStep('downward_dog', 10 * secondsPerBreath),
      const FlowStep('dolphin', 10 * secondsPerBreath),
      const FlowStep('cat_cow', 10 * secondsPerBreath,
          note: 'Repeat 10–12 times'),
      const FlowStep('camel', 20, note: 'Hold 15–20 seconds'),
      const FlowStep('childs_pose', 5 * secondsPerBreath,
          note: 'Release the lower back after the backbend'),
      const FlowStep('boat', 30, note: 'Round 1 of 3'),
      const FlowStep('boat', 30, note: 'Round 2 of 3'),
      const FlowStep('boat', 30, note: 'Round 3 of 3'),
      const FlowStep('seated_forward_bend', 10 * secondsPerBreath),
      const FlowStep('bridge', 10 * secondsPerBreath),
      ...bothSides('wind_relieving', 5 * secondsPerBreath),
      ...bothSides('supine_twist', 5 * secondsPerBreath),
      const FlowStep('legs_up_wall', 10 * secondsPerBreath),
      const FlowStep('corpse', 3 * 60),
    ],
  ),
  YogaFlow(
    'face_yoga',
    'Face yoga',
    'Daily face yoga and double-chin exercises, about 6 minutes.',
    [
      const FlowStep('cheek_puff', 50, note: '10 per side, hold 5 seconds'),
      const FlowStep('cheek_puff', 50, note: 'Other cheek'),
      const FlowStep('fish_face', 50, note: '10 rounds, hold 5 seconds'),
      const FlowStep('tongue_stretch', 50, note: '5 rounds, hold 10 seconds'),
      const FlowStep('kiss_the_sky', 50, note: '10 rounds'),
      const FlowStep('forehead_smoother', 40, note: '10 rounds'),
      const FlowStep('jaw_release', 40, note: '10 per side'),
      const FlowStep('nose_shortener', 40, note: '10 rounds'),
    ],
    style: 'face',
  ),
  YogaFlow(
    'bedtime',
    'Bedtime yoga + meditation',
    'Wind down for sleep in about 14 minutes.',
    [
      const FlowStep('childs_pose', 2 * 60, note: 'Knees wide, arms forward'),
      const FlowStep('seated_forward_bend', 2 * 60),
      const FlowStep('legs_up_wall', 5 * 60),
      const FlowStep('box_breathing', 5 * 60),
    ],
    style: 'restorative',
  ),
];

YogaFlow? myFlowByKey(String key) =>
    myYogaFlows.where((f) => f.key == key).firstOrNull;
