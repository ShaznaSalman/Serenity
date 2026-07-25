import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../routines/routine_editors.dart' show routineColors;
import '../motion/motion_view.dart';
import 'body_providers.dart';
import 'exercise_screens.dart';
import 'workout_logic.dart';

/// Starts a workout (from [templateId] if given) and opens the logger.
/// If one is already in progress, offers to resume it instead.
Future<void> startWorkoutFlow(BuildContext context, WidgetRef ref,
    {int? templateId, required String name}) async {
  final db = ref.read(databaseProvider);
  final active = await db.watchActiveWorkout().first;
  if (!context.mounted) return;
