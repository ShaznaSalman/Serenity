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
