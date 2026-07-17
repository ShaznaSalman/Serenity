import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../routines/routine_editors.dart' show routineColors;
import '../motion/motion_view.dart';
import 'body_providers.dart';
import 'exercise_library.dart';
import 'plan_screens.dart';
import 'workout_generator.dart';
import 'workout_logic.dart';

const _gearChoices = [
  'none', 'dumbbell', 'kettlebell', 'band', 'barbell', 'bench',
  'pullup_bar', 'cable', 'machine', 'rope',
];

class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key});

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  final _gear = <String>{'none'};
  final _groups = <String>{'Full body'};
  int _minutes = 20;
  int _seed = DateTime.now().millisecondsSinceEpoch;
  List<GeneratedItem>? _plan;

  void _generate() {
    final library = ref.read(exercisesProvider).value ?? const [];
    setState(() {
      _seed++;
      _plan = generateWorkout(
        library: library,
        equipment: _gear,
        groups: _groups,
        minutes: _minutes,
        seed: _seed,
      );
    });
  }

  void _swap(int i) {
    final library = ref.read(exercisesProvider).value ?? const [];
    final plan = _plan!;
    final next = swapFor(plan[i].exercise, plan, library, _gear, ++_seed);
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No other exercise for that muscle with your equipment.')));
      return;
    }
    final old = plan[i];
    setState(() {
      _plan = [...plan]..[i] = GeneratedItem(next, old.sets,
