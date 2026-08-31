import 'dart:math' as math;

import 'yoga_library.dart';

/// How long one pose is held, by style.
int holdSeconds(String style) => switch (style) {
      'vinyasa' => 30,
      'hatha' => 45,
      'yin' => 180,
      _ => 240, // restorative
    };

/// Builds a fresh session of about [minutes] for [style], favouring poses
/// that match [focus]. Deterministic for a given [seed].
YogaFlow buildYogaSession({
  required int minutes,
  required String style,
  Set<String> focus = const {},
  bool beginner = true,
  int seed = 0,
}) {
  final rnd = math.Random(seed);
  final budget = minutes * 60;
  final hold = holdSeconds(style);
  final gentle = style == 'yin' || style == 'restorative';
  final maxIntensity = gentle ? 1 : (beginner ? 2 : 3);
  final steps = <FlowStep>[];
  final used = <String>{};
  int total() => steps.fold(0, (s, x) => s + x.seconds);

  void add(YogaPose p, int seconds) {
    used.add(p.key);
    if (p.sided) {
      steps.addAll(bothSides(p.key, seconds));
    } else {
      steps.add(FlowStep(p.key, seconds));
    }
  }

  int cost(YogaPose p, int seconds) => p.sided ? seconds * 2 : seconds;
