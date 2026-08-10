import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'body_providers.dart';
import 'program_library.dart';
import 'workout_logic.dart';

final activeEnrollmentProvider = StreamProvider<ProgramEnrollment?>((ref) {
  return ref.watch(databaseProvider).watchActiveEnrollment();
});

final oneRepMaxesProvider = StreamProvider<Map<int, double>>((ref) {
  return ref.watch(databaseProvider).watchOneRepMaxes();
});

/// Library exercises by key.
final exercisesByKeyProvider = Provider<Map<String, Exercise>>((ref) {
  final list = ref.watch(exercisesProvider).value ?? const [];
  return {for (final e in list) if (e.key != null) e.key!: e};
});

/// 1RMs keyed by exercise key (what [prescribe] expects).
final oneRepMaxesByKeyProvider = Provider<Map<String, double>>((ref) {
  final byId = ref.watch(oneRepMaxesProvider).value ?? const {};
  final byKey = ref.watch(exercisesByKeyProvider);
  return {
    for (final e in byKey.entries)
      e.key: ?byId[e.value.id],
  };
});

class ProgramsScreen extends ConsumerWidget {
  const ProgramsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeEnrollmentProvider).value;
