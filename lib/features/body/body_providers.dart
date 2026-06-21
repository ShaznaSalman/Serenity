import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';

final exercisesProvider = StreamProvider<List<Exercise>>((ref) {
  return ref.watch(databaseProvider).watchExercises();
});

/// Exercises by id, for quick lookups while rendering sets.
final exerciseMapProvider = Provider<Map<int, Exercise>>((ref) {
  final list = ref.watch(exercisesProvider).value ?? const [];
  return {for (final e in list) e.id: e};
});

final exerciseProvider = StreamProvider.family<Exercise?, int>((ref, id) {
  return ref.watch(databaseProvider).watchExercise(id);
});

final workoutTemplatesProvider = StreamProvider<List<WorkoutTemplate>>((ref) {
  return ref.watch(databaseProvider).watchWorkoutTemplates();
});

final workoutTemplateProvider =
    StreamProvider.family<WorkoutTemplate?, int>((ref, id) {
  return ref.watch(databaseProvider).watchWorkoutTemplate(id);
});

final templateExercisesProvider =
    StreamProvider.family<List<(TemplateExercise, Exercise)>, int>((ref, id) {
  return ref.watch(databaseProvider).watchTemplateExercises(id);
});

final activeWorkoutProvider = StreamProvider<Workout?>((ref) {
  return ref.watch(databaseProvider).watchActiveWorkout();
});

final workoutProvider = StreamProvider.family<Workout?, int>((ref, id) {
  return ref.watch(databaseProvider).watchWorkout(id);
});

final workoutSetsProvider =
    StreamProvider.family<List<WorkoutSet>, int>((ref, workoutId) {
  return ref.watch(databaseProvider).watchSetsOf(workoutId);
});

final finishedWorkoutsProvider = StreamProvider<List<Workout>>((ref) {
  return ref.watch(databaseProvider).watchFinishedWorkouts();
});

/// Done sets of one exercise across finished workouts, oldest first.
final exerciseHistoryProvider =
    StreamProvider.family<List<(WorkoutSet, DateTime)>, int>((ref, id) {
  return ref.watch(databaseProvider).watchHistoryOf(id);
});

/// Done sets over the last 7 days (for the weekly summary).
final weekSetsProvider = StreamProvider<List<(WorkoutSet, DateTime)>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(databaseProvider)
      .watchDoneSetsSince(today.subtract(const Duration(days: 6)));
});
