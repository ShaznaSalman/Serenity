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

