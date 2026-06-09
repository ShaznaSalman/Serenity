import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/voice.dart';
import '../motion/motion_view.dart';
import 'body_providers.dart';
import 'exercise_screens.dart';
import 'workout_logic.dart';

/// Previous-time sets for an exercise ("last time" hints).
final _previousSetsProvider =
    FutureProvider.autoDispose.family<List<WorkoutSet>, int>((ref, exId) {
  return ref.watch(databaseProvider).lastSetsFor(exId);
});

/// Live logging of an in-progress workout.
class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  Timer? _ticker;
  Timer? _restTimer;
  int _restLeft = 0;
  int _restTotal = 0;

  /// Set while this screen finishes/discards, so the "already finished"
  /// redirect in build() doesn't navigate a second time.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // Repaint once a second for the elapsed clock.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }

  void _startRest(int seconds) {
    _restTimer?.cancel();
