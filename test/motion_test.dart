import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/features/body/exercise_library.dart';
import 'package:serenity/features/motion/figure.dart';
import 'package:serenity/features/motion/motion_view.dart';
import 'package:serenity/features/motion/moves.dart';
import 'package:serenity/features/yoga/yoga_library.dart';

void main() {
  test('every exercise and yoga pose has an animation', () {
    for (final e in exerciseLibrary) {
      expect(hasMotion(e.key), isTrue, reason: e.key);
    }
    for (final p in yogaPoses) {
      expect(hasMotion(p.key), isTrue, reason: p.key);
    }
  });

  test('joints stay finite and on or above the floor', () {
