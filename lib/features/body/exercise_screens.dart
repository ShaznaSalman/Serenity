import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../motion/motion_view.dart';
import 'body_providers.dart';
import 'exercise_library.dart';
import 'workout_logic.dart';

/// Opens the library as a picker and returns the chosen exercise.
Future<Exercise?> pickExercise(BuildContext context) {
  return Navigator.of(context).push<Exercise>(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const ExerciseLibraryScreen(picking: true),
  ));
}

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key, this.picking = false});
  final bool picking;

  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  String _query = '';
  String? _muscle;
  String? _equipment;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(exercisesProvider).value ?? const <Exercise>[];
    final q = _query.toLowerCase();
    final list = all.where((e) {
