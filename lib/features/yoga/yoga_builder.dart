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
