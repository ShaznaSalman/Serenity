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
