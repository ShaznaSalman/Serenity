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

