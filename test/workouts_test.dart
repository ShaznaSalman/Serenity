import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/features/body/exercise_library.dart';
import 'package:serenity/features/body/workout_logic.dart';
import 'package:serenity/features/body/workout_templates.dart';

WorkoutSet _set({
  double? weight,
  int? reps,
  int? seconds,
  bool done = true,
  String type = 'normal',
}) =>
    WorkoutSet(
      id: 1,
      workoutId: 1,
      exerciseId: 1,
      exerciseOrder: 0,
      setIndex: 0,
      setType: type,
      weight: weight,
      reps: reps,
      seconds: seconds,
      done: done,
    );

void main() {
  group('library', () {
    test('keys unique, labels known, instructions present', () {
      final keys = exerciseLibrary.map((e) => e.key).toList();
      expect(keys.toSet().length, keys.length);
      for (final e in exerciseLibrary) {
        expect(muscleLabels, contains(e.primary), reason: e.key);
        for (final m in e.secondary) {
          expect(muscleLabels, contains(m), reason: '${e.key} $m');
        }
