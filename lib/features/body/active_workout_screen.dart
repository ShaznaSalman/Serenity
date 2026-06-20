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
    if (seconds <= 0) return;
    setState(() {
      _restLeft = seconds;
      _restTotal = seconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_restLeft <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        ref.read(voiceCoachProvider).say('Rest over. Next set.');
        setState(() => _restLeft = 0);
      } else {
        if (_restLeft == 11) ref.read(voiceCoachProvider).say('10 seconds');
        setState(() => _restLeft--);
      }
    });
  }

  void _adjustRest(int delta) {
    if (_restLeft == 0) return;
    setState(() {
      _restLeft = (_restLeft + delta).clamp(1, 3600);
      _restTotal = _restTotal + delta < _restLeft ? _restLeft : _restTotal + delta;
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() => _restLeft = 0);
  }

  /// Called after a set is ticked: rest timer + record check.
  Future<void> _onSetDone(WorkoutSet set, Exercise ex) async {
    HapticFeedback.mediumImpact();
    _startRest(set.restSeconds ?? 90);
    final history = await ref
        .read(databaseProvider)
        .watchHistoryOf(ex.id)
        .first;
    final before = PersonalBests.of(history.map((h) => h.$1));
    final updated = set.copyWith(done: true);
    final beaten = recordsBeaten(updated, before, ex.kind);
    if (beaten.isNotEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('🏆 New record on ${ex.name}: '
            '${beaten.map((k) => k.label.toLowerCase()).join(', ')}'),
      ));
    }
  }

  Future<void> _finish(List<WorkoutSet> sets) async {
    final undone = sets.where((s) => !s.done).length;
    if (undone > 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Finish workout?'),
          content: Text('$undone unticked set${undone == 1 ? '' : 's'} '
              'will be left out.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep going')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Finish')),
          ],
        ),
      );
      if (ok != true) return;
    }
    _leaving = true;
    final saved = await ref.read(databaseProvider).finishWorkout(widget.id);
    if (!mounted) return;
    if (saved) {
      context.pushReplacement('/body/workouts/${widget.id}?done=1');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Nothing was ticked, so the workout was discarded.')));
      context.pop();
    }
  }

  Future<void> _discard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard this workout?'),
        content: const Text('Everything logged in it will be deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Discard')),
        ],
      ),
    );
    if (ok != true) return;
    _leaving = true;
    await ref.read(databaseProvider).discardWorkout(widget.id);
    if (mounted) context.pop();
  }

  Future<void> _addExercise() async {
    final ex = await pickExercise(context);
    if (ex == null) return;
    await ref
        .read(databaseProvider)
        .addExerciseToWorkout(widget.id, ex.id, sets: ex.kind == 'distance_time' ? 1 : 3);
  }

  @override
  Widget build(BuildContext context) {
    final workout = ref.watch(workoutProvider(widget.id)).value;
    final sets = ref.watch(workoutSetsProvider(widget.id)).value;
    final exMap = ref.watch(exerciseMapProvider);
    final t = Theme.of(context).textTheme;

    if (workout == null || sets == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (workout.endedAt != null && !_leaving) {
      // Finished elsewhere: show the summary instead.
      _leaving = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pushReplacement('/body/workouts/${widget.id}');
      });
    }

    final groups = <int, List<WorkoutSet>>{};
    for (final s in sets) {
      (groups[s.exerciseOrder] ??= []).add(s);
    }
    final elapsed = DateTime.now().difference(workout.startedAt);
    final doneCount = sets.where((s) => s.done).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(workout.name, overflow: TextOverflow.ellipsis),
            Text(
              '${_clock(elapsed)} · $doneCount/${sets.length} sets · '
              '${formatWeight(workoutVolume(sets))} kg',
              style: t.labelMedium,
            ),
          ],
        ),
        actions: [
          const VoiceToggleButton(),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: () => _finish(sets),
              child: const Text('Finish'),
            ),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
            children: [
              for (final e in groups.entries)
                if (exMap[e.value.first.exerciseId] case final ex?)
                  _ExerciseBlock(
                    key: ValueKey('ex-${e.key}'),
                    workoutId: widget.id,
                    order: e.key,
                    exercise: ex,
                    sets: e.value,
                    onSetDone: (s) => _onSetDone(s, ex),
                  ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _addExercise,
                icon: const Icon(Icons.add),
                label: const Text('Add exercise'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _discard,
                style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error),
                child: const Text('Discard workout'),
              ),
            ],
          ),
        ),
        if (_restLeft > 0)
          _RestBar(
            left: _restLeft,
            total: _restTotal,
            onAdjust: _adjustRest,
            onSkip: _skipRest,
          ),
      ]),
    );
  }

  static String _clock(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    final mm = m.toString().padLeft(2, '0'), ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }
}

final _compact = ButtonStyle(
  visualDensity: VisualDensity.compact,
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  minimumSize: const WidgetStatePropertyAll(Size(44, 40)),
);

class _RestBar extends StatelessWidget {
  const _RestBar({
    required this.left,
    required this.total,
    required this.onAdjust,
    required this.onSkip,
  });
  final int left;
  final int total;
  final ValueChanged<int> onAdjust;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          LinearProgressIndicator(value: total == 0 ? 0 : left / total),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(children: [
              const Icon(Icons.timer_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Rest ${formatSeconds(left)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              TextButton(
                  style: _compact,
                  onPressed: () => onAdjust(-15),
                  child: const Text('−15')),
              TextButton(
                  style: _compact,
                  onPressed: () => onAdjust(15),
                  child: const Text('+15')),
              const SizedBox(width: 4),
              FilledButton(
                  style: _compact,
                  onPressed: onSkip,
                  child: const Text('Skip')),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ExerciseBlock extends ConsumerWidget {
  const _ExerciseBlock({
    super.key,
    required this.workoutId,
    required this.order,
    required this.exercise,
    required this.sets,
    required this.onSetDone,
  });
  final int workoutId;
  final int order;
  final Exercise exercise;
  final List<WorkoutSet> sets;
  final ValueChanged<WorkoutSet> onSetDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(databaseProvider);
    final prev = ref.watch(_previousSetsProvider(exercise.id)).value ?? const [];
    final kind = exercise.kind;
    final t = Theme.of(context).textTheme;
    final working = sets.where((s) => s.setType != 'warmup').toList();
    final hasWarmups = sets.any((s) => s.setType == 'warmup');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              if (hasMotion(exercise.key))
                GestureDetector(
                  onTap: () => context.push('/body/exercises/${exercise.id}'),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12, top: 4),
                    child: MotionView(exercise.key,
                        muscle: exercise.primaryMuscle, size: 84),
                  ),
                ),
              Expanded(
                child: InkWell(
                  onTap: () => context.push('/body/exercises/${exercise.id}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(exercise.name,
                        style: t.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary)),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  switch (v) {
                    case 'warmup':
                      final w = working.first.weight ?? 0;
                      final ramp = warmupSets(w);
                      if (ramp.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                                'Enter a working weight above the empty bar first.')));
                        return;
                      }
                      await db.addWarmupSets(workoutId, order, ramp);
                    case 'plates':
                      context.push(
                          '/body/plates?kg=${formatWeight(working.first.weight ?? 0)}');
                    case 'remove':
                      await db.removeExerciseFromWorkout(workoutId, order);
                  }
                },
                itemBuilder: (_) => [
                  if (kind == 'weight_reps' && !hasWarmups && working.isNotEmpty)
                    const PopupMenuItem(
                        value: 'warmup', child: Text('Add warm-up sets')),
                  if (kind == 'weight_reps' && working.isNotEmpty)
                    const PopupMenuItem(
                        value: 'plates', child: Text('Plate calculator')),
                  const PopupMenuItem(
                      value: 'remove', child: Text('Remove exercise')),
                ],
              ),
            ]),
            _HeaderRow(kind: kind),
            for (final s in sets)
              _SetRow(
                key: ValueKey(s.id),
                set: s,
                kind: kind,
                label: s.setType == 'warmup'
                    ? 'W'
                    : '${working.indexOf(s) + 1}',
                previous: s.setType == 'warmup'
                    ? null
                    : _prevFor(prev, working.indexOf(s)),
                onDone: onSetDone,
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => db.addSet(workoutId, order),
                icon: const Icon(Icons.add),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static WorkoutSet? _prevFor(List<WorkoutSet> prev, int i) =>
      i < 0 || prev.isEmpty ? null : (i < prev.length ? prev[i] : prev.last);
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    Widget cell(String s, int flex) =>
        Expanded(flex: flex, child: Text(s, style: style, textAlign: TextAlign.center));
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Row(children: [
        cell('SET', 2),
        cell('LAST TIME', 5),
        ...switch (kind) {
          'weight_reps' => [cell('KG', 4), cell('REPS', 3)],
          'reps' => [cell('REPS', 7)],
          'time' => [cell('SECONDS', 7)],
          _ => [cell('KM', 4), cell('MIN', 3)],
        },
        const SizedBox(width: 48),
      ]),
    );
  }
}

/// One editable set row. Writes every edit straight to the database.
class _SetRow extends ConsumerStatefulWidget {
  const _SetRow({
    super.key,
    required this.set,
    required this.kind,
    required this.label,
    required this.previous,
    required this.onDone,
  });
  final WorkoutSet set;
  final String kind;
  final String label;
  final WorkoutSet? previous;
  final ValueChanged<WorkoutSet> onDone;

  @override
  ConsumerState<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends ConsumerState<_SetRow> {
  late final _a = TextEditingController(text: _initialA());
  late final _b = TextEditingController(text: _initialB());

  String _initialA() => switch (widget.kind) {
        'weight_reps' => formatWeight(widget.set.weight),
        'reps' => widget.set.reps?.toString() ?? '',
        'time' => widget.set.seconds?.toString() ?? '',
        _ => formatWeight(widget.set.distanceKm),
      };

  String _initialB() => switch (widget.kind) {
        'weight_reps' => widget.set.reps?.toString() ?? '',
        'distance_time' => widget.set.seconds == null
            ? ''
            : formatWeight(widget.set.seconds! / 60),
        _ => '',
      };

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  WorkoutSetsCompanion _values() {
    double? d(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
    int? i(String s) => int.tryParse(s.trim());
    return switch (widget.kind) {
      'weight_reps' =>
        WorkoutSetsCompanion(weight: Value(d(_a.text)), reps: Value(i(_b.text))),
      'reps' => WorkoutSetsCompanion(reps: Value(i(_a.text))),
      'time' => WorkoutSetsCompanion(seconds: Value(i(_a.text))),
      _ => WorkoutSetsCompanion(
          distanceKm: Value(d(_a.text)),
          seconds: Value(d(_b.text) == null ? null : (d(_b.text)! * 60).round())),
    };
  }

  void _save() =>
      ref.read(databaseProvider).updateSet(widget.set.id, _values());

  Future<void> _toggleDone() async {
    final done = !widget.set.done;
    final values = _values();
    await ref.read(databaseProvider).updateSet(
        widget.set.id,
        values.copyWith(
          done: Value(done),
          completedAt: Value(done ? DateTime.now() : null),
        ));
    if (done) {
      widget.onDone(widget.set.copyWith(
        weight: Value(
            values.weight.present ? values.weight.value : widget.set.weight),
        reps: Value(values.reps.present ? values.reps.value : widget.set.reps),
        seconds: Value(values.seconds.present
            ? values.seconds.value
            : widget.set.seconds),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = widget.set.done;
    final prevText = widget.previous == null
        ? '—'
        : describeSet(widget.previous!, widget.kind);

    Widget field(TextEditingController c, int flex, {bool decimal = false}) =>
        Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: TextField(
              controller: c,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.numberWithOptions(decimal: decimal),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
              onChanged: (_) => _save(),
            ),
          ),
        );

    return Dismissible(
      key: ValueKey('dismiss-${widget.set.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) => ref.read(databaseProvider).deleteSet(widget.set.id),
      child: Container(
        color: done ? scheme.primaryContainer.withValues(alpha: 0.5) : null,
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(
            flex: 2,
            child: Text(widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: widget.set.setType == 'warmup' ? scheme.tertiary : null,
                )),
          ),
          Expanded(
            flex: 5,
            child: Text(prevText,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall),
          ),
          ...switch (widget.kind) {
            'weight_reps' => [field(_a, 4, decimal: true), field(_b, 3)],
            'reps' || 'time' => [field(_a, 7)],
            _ => [field(_a, 4, decimal: true), field(_b, 3, decimal: true)],
          },
          IconButton(
            tooltip: done ? 'Untick' : 'Done',
            onPressed: _toggleDone,
            icon: Icon(done ? Icons.check_circle : Icons.check_circle_outline,
                color: done ? scheme.primary : null),
          ),
        ]),
      ),
    );
  }
}
