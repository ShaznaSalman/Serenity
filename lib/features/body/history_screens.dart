import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'body_providers.dart';
import 'workout_logic.dart';

class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(finishedWorkoutsProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Workout history')),
      body: workouts == null
          ? const Center(child: CircularProgressIndicator())
          : workouts.isEmpty
              ? const Center(child: Text('Finished workouts show up here.'))
              : ListView.builder(
                  itemCount: workouts.length,
                  itemBuilder: (_, i) {
                    final w = workouts[i];
                    final mins =
                        w.endedAt!.difference(w.startedAt).inMinutes;
                    return ListTile(
                      leading: const Icon(Icons.fitness_center),
                      title: Text(w.name),
                      subtitle: Text(
                          '${DateFormat('EEE d MMM yyyy, h:mm a').format(w.startedAt)} · $mins min'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/body/workouts/${w.id}'),
                    );
                  },
                ),
    );
  }
}

/// Summary of one finished workout. With [justFinished] it celebrates.
class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen(
      {super.key, required this.id, this.justFinished = false});
  final int id;
  final bool justFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(workoutProvider(id)).value;
    final sets = ref.watch(workoutSetsProvider(id)).value ?? const [];
    final exMap = ref.watch(exerciseMapProvider);
    final t = Theme.of(context).textTheme;
    if (w == null) return Scaffold(appBar: AppBar());

    final groups = <int, List<WorkoutSet>>{};
    for (final s in sets) {
      (groups[s.exerciseOrder] ??= []).add(s);
    }
    final duration = (w.endedAt ?? DateTime.now()).difference(w.startedAt);

    return Scaffold(
      appBar: AppBar(
        title: Text(justFinished ? 'Workout complete' : w.name),
        actions: [
          if (!justFinished)
            IconButton(
              tooltip: 'Delete workout',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete this workout?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete')),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref.read(databaseProvider).deleteWorkout(id);
                  if (context.mounted) context.pop();
                }
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (justFinished)
            Center(
              child: const Text('💪', style: TextStyle(fontSize: 64))
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.elasticOut),
            ),
          Text(w.name, style: t.headlineSmall),
          Text(DateFormat('EEEE d MMMM yyyy, h:mm a').format(w.startedAt)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _Pill(Icons.timer_outlined, '${duration.inMinutes} min'),
            _Pill(Icons.fitness_center,
                '${formatWeight(workoutVolume(sets))} kg volume'),
            _Pill(Icons.check, '${sets.where((s) => s.done).length} sets'),
          ]),
          const SizedBox(height: 16),
          for (final g in groups.values)
            if (exMap[g.first.exerciseId] case final ex?)
              _ExerciseSummary(
                exercise: ex,
                sets: g,
                workoutStart: w.startedAt,
              ),
          if (justFinished) ...[
            const SizedBox(height: 16),
            FilledButton(
                onPressed: () => context.pop(), child: const Text('Done')),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: Icon(icon, size: 18), label: Text(text));
  }
}

class _ExerciseSummary extends ConsumerWidget {
  const _ExerciseSummary({
    required this.exercise,
    required this.sets,
    required this.workoutStart,
  });
  final Exercise exercise;
  final List<WorkoutSet> sets;
  final DateTime workoutStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history =
        ref.watch(exerciseHistoryProvider(exercise.id)).value ?? const [];
    // Bests from workouts before this one, to mark records set here.
    final before = PersonalBests.of(
        history.where((h) => h.$2.isBefore(workoutStart)).map((h) => h.$1));
    final t = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => context.push('/body/exercises/${exercise.id}'),
              child: Text(exercise.name, style: t.titleMedium),
            ),
            const SizedBox(height: 6),
            for (final s in sets)
              Builder(builder: (context) {
                final prs = recordsBeaten(s, before, exercise.kind);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Expanded(child: Text(describeSet(s, exercise.kind))),
                    if (prs.isNotEmpty)
                      Tooltip(
                        message: prs.map((k) => k.label).join(', '),
                        child: const Text('🏆'),
                      ),
                  ]),
                );
              }),
          ],
        ),
      ),
    );
  }
}

/// Which plates to load for a target weight.
class PlateCalculatorScreen extends StatefulWidget {
  const PlateCalculatorScreen({super.key, this.initialKg});
  final double? initialKg;

  @override
  State<PlateCalculatorScreen> createState() => _PlateCalculatorScreenState();
}

class _PlateCalculatorScreenState extends State<PlateCalculatorScreen> {
  late final _target =
      TextEditingController(text: formatWeight(widget.initialKg ?? 60));
  double _bar = 20;

  @override
  Widget build(BuildContext context) {
    final target =
        double.tryParse(_target.text.replaceAll(',', '.')) ?? 0;
    final result = platesFor(target, bar: _bar);
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Plate calculator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Target weight (kg)'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text('Bar', style: t.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<double>(
            segments: const [
              ButtonSegment(value: 20, label: Text('20 kg')),
              ButtonSegment(value: 15, label: Text('15 kg')),
              ButtonSegment(value: 10, label: Text('10 kg')),
            ],
            selected: {_bar},
            onSelectionChanged: (s) => setState(() => _bar = s.first),
          ),
          const SizedBox(height: 24),
          if (target <= _bar)
            Text('Just the bar.', style: t.titleMedium)
          else ...[
            Text('Each side', style: t.titleMedium),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in result.perSide)
                Container(
                  width: 36 + p * 1.6,
                  height: 36 + p * 2.4,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(formatWeight(p),
                      style: TextStyle(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800)),
                ),
            ]),
            if (result.remainder > 0.01) ...[
              const SizedBox(height: 12),
              Text(
                '${formatWeight(result.remainder)} kg can’t be made with '
                'standard plates. Closest: '
                '${formatWeight(target - result.remainder)} kg.',
                style: t.bodyMedium?.copyWith(color: scheme.error),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
