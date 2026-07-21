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
          reps: next.kind == 'time' ? null : (old.reps ?? 12),
          seconds: next.kind == 'time' ? (old.seconds ?? 30) : null);
    });
  }

  String _name() => _groups.contains('Full body') || _groups.isEmpty
      ? 'Quick full-body workout'
      : 'Quick ${_groups.join(' + ').toLowerCase()} workout';

  Future<void> _start() async {
    final plan = _plan;
    if (plan == null || plan.isEmpty) return;
    final db = ref.read(databaseProvider);
    final active = await db.watchActiveWorkout().first;
    if (!mounted) return;
    if (active != null) {
      // Let the shared flow handle resume/discard first.
      await startWorkoutFlow(context, ref, name: _name());
      return;
    }
    final id = await db.startWorkout(name: _name());
    for (final item in plan) {
      await db.addExerciseToWorkout(id, item.exercise.id,
          sets: item.sets,
          defaultReps: item.reps,
          defaultSeconds: item.seconds,
          rest: 45);
    }
    if (mounted) context.pushReplacement('/body/workout/$id');
  }

  Future<void> _saveAsPlan() async {
    final plan = _plan;
    if (plan == null || plan.isEmpty) return;
    final db = ref.read(databaseProvider);
    final count = ref.read(workoutTemplatesProvider).value?.length ?? 0;
    final id = await db.createWorkoutTemplate(
      WorkoutTemplatesCompanion.insert(
        name: _name(),
        colorValue: routineColors[count % routineColors.length],
        createdAt: DateTime.now(),
      ),
      [
        for (final item in plan)
          TemplateExercisesCompanion.insert(
            templateId: 0,
            exerciseId: item.exercise.id,
            position: 0,
            sets: Value(item.sets),
            targetReps: Value(item.reps),
            targetSeconds: Value(item.seconds),
            restSeconds: const Value(45),
          ),
      ],
    );
    if (mounted) context.pushReplacement('/body/plans/$id');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final plan = _plan;
    // Watching keeps the library loaded, so Build never sees an empty list.
    final ready = ref.watch(exercisesProvider).hasValue;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick workout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('What do you have?', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final g in _gearChoices)
              FilterChip(
                label: Text(equipmentLabels[g]!),
                selected: _gear.contains(g),
                onSelected: (on) => setState(() {
                  on ? _gear.add(g) : _gear.remove(g);
                  if (_gear.isEmpty) _gear.add('none');
                }),
              ),
          ]),
          const SizedBox(height: 16),
          Text('What to train?', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final g in targetGroups.keys)
              FilterChip(
                label: Text(g),
                selected: _groups.contains(g),
                onSelected: (on) => setState(() {
                  if (g == 'Full body') {
                    _groups
                      ..clear()
                      ..add(g);
                  } else {
                    _groups.remove('Full body');
                    on ? _groups.add(g) : _groups.remove(g);
                    if (_groups.isEmpty) _groups.add('Full body');
                  }
                }),
              ),
          ]),
          const SizedBox(height: 16),
          Text('How long?', style: t.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 10, label: Text('10 min')),
              ButtonSegment(value: 20, label: Text('20 min')),
              ButtonSegment(value: 30, label: Text('30 min')),
              ButtonSegment(value: 45, label: Text('45 min')),
            ],
            selected: {_minutes},
            onSelectionChanged: (s) => setState(() => _minutes = s.first),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: ready ? _generate : null,
            icon: Icon(plan == null ? Icons.auto_awesome : Icons.shuffle),
            label: Text(plan == null ? 'Build my workout' : 'Shuffle'),
          ),
          if (plan != null) ...[
            const SizedBox(height: 20),
            if (plan.isEmpty)
              const Text('Nothing matches that equipment and muscle choice. '
                  'Try adding equipment or picking Full body.')
            else ...[
              Text('${plan.length} exercises', style: t.titleMedium),
              const SizedBox(height: 4),
              for (final (i, item) in plan.indexed)
                Card(
                  margin: const EdgeInsets.only(top: 8),
                  child: ListTile(
                    leading: MotionThumb(item.exercise.key,
                        muscle: item.exercise.primaryMuscle),
                    title: Text(item.exercise.name),
                    subtitle: Text([
                      muscleLabels[item.exercise.primaryMuscle] ??
                          item.exercise.primaryMuscle,
                      '${item.sets} × '
                          '${item.seconds != null ? formatSeconds(item.seconds!) : '${item.reps}'}',
                    ].join(' · ')),
                    onTap: () => context.push('/body/exercises/${item.exercise.id}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: 'Swap',
                        icon: const Icon(Icons.swap_horiz),
                        onPressed: () => _swap(i),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        icon: const Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _plan = [...plan]..removeAt(i)),
                      ),
                    ]),
                  ),
                ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saveAsPlan,
                    child: const Text('Save as plan'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start'),
                  ),
                ),
              ]),
            ],
          ],
        ],
      ),
    );
  }
}
