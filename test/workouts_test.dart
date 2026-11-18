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
