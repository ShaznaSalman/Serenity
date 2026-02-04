import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

/// Recent mood check-ins (newest first).
final recentMoodsProvider = StreamProvider<List<Mood>>((ref) {
  return ref.watch(databaseProvider).watchRecentMoods();
});

/// The most recent mood logged today, or null if none yet.
final todayMoodProvider = StreamProvider<Mood?>((ref) {
  return ref.watch(databaseProvider).watchLatestMoodToday();
});
