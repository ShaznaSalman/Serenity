import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

/// Active (non-archived) habits.
final activeHabitsProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(databaseProvider).watchActiveHabits();
});

/// Set of habit ids completed today (derived from today's logs).
final completedTodayProvider = StreamProvider<Set<int>>((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .watchLogsForDay(DateTime.now())
      .map((logs) => logs.map((l) => l.habitId).toSet());
});
