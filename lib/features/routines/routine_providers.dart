import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';
import 'routine_logic.dart';

final routinesProvider = StreamProvider<List<Routine>>((ref) {
  return ref.watch(databaseProvider).watchRoutines();
});

final activeStepsProvider = StreamProvider<List<RoutineStep>>((ref) {
  return ref.watch(databaseProvider).watchActiveSteps();
});

final routineProvider = StreamProvider.family<Routine?, int>((ref, id) {
  return ref.watch(databaseProvider).watchRoutine(id);
});

final stepsOfProvider =
    StreamProvider.family<List<RoutineStep>, int>((ref, routineId) {
  return ref.watch(databaseProvider).watchStepsOf(routineId);
});

/// Step ids ticked off today.
final doneTodayProvider = StreamProvider<Set<int>>((ref) {
  return ref
      .watch(databaseProvider)
      .watchDoneStepIds(ref.watch(todayProvider));
});

/// Completions over the last 60 days (for streaks).
final recentCompletionsProvider = StreamProvider<List<StepCompletion>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(databaseProvider)
      .watchCompletionsSince(today.subtract(const Duration(days: 60)));
});

/// Today's timeline across all active routines.
