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
