import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../routines/routine_editors.dart' show routineColors;
import '../motion/motion_view.dart';
import 'body_providers.dart';
import 'exercise_screens.dart';
import 'workout_logic.dart';

/// Starts a workout (from [templateId] if given) and opens the logger.
/// If one is already in progress, offers to resume it instead.
Future<void> startWorkoutFlow(BuildContext context, WidgetRef ref,
    {int? templateId, required String name}) async {
  final db = ref.read(databaseProvider);
  final active = await db.watchActiveWorkout().first;
  if (!context.mounted) return;
  if (active != null) {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('A workout is in progress'),
        content: Text('“${active.name}” hasn’t been finished yet.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, 'discard'),
              child: const Text('Discard it')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, 'resume'),
              child: const Text('Resume')),
        ],
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'resume') {
      context.push('/body/workout/${active.id}');
      return;
    }
    await db.discardWorkout(active.id);
  }
  final id = await db.startWorkout(name: name, templateId: templateId);
  if (context.mounted) context.push('/body/workout/$id');
}

/// Edit one plan and start it.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(workoutTemplateProvider(id)).value;
    final slots = ref.watch(templateExercisesProvider(id)).value ?? const [];
    final db = ref.read(databaseProvider);
    if (plan == null) return Scaffold(appBar: AppBar());

    return Scaffold(
      appBar: AppBar(
        title: Text(plan.name),
        actions: [
          IconButton(
            tooltip: 'Rename',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editPlan(context, db, plan),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v != 'delete') return;
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text('Delete “${plan.name}”?'),
                  content: const Text(
                      'Past workouts done from this plan are kept.'),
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
                await db.deleteWorkoutTemplate(id);
                if (context.mounted) context.pop();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Delete plan')),
            ],
          ),
        ],
      ),
      floatingActionButton: slots.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  startWorkoutFlow(context, ref, templateId: id, name: plan.name),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start workout'),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          if (plan.note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(plan.note!),
            ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: slots.length,
            // newIndex is already adjusted for the removed item.
            onReorderItem: (from, to) {
              final ids = [for (final (s, _) in slots) s.id];
              ids.insert(to, ids.removeAt(from));
              db.reorderTemplateExercises(ids);
            },
            itemBuilder: (context, i) {
              final (slot, ex) = slots[i];
              return ListTile(
                key: ValueKey(slot.id),
                leading: MotionThumb(ex.key, muscle: ex.primaryMuscle),
                title: Text(ex.name),
                subtitle: Text([
                  _target(slot, ex.kind),
                  if (slot.restSeconds > 0) 'rest ${formatSeconds(slot.restSeconds)}',
                  if (slot.note != null) slot.note!,
                ].join(' · ')),
                onTap: () => _editSlot(context, db, slot, ex),
                trailing: ReorderableDragStartListener(
                  index: i,
                  child: const Icon(Icons.drag_handle),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () async {
                final ex = await pickExercise(context);
                if (ex == null) return;
                await db.addTemplateExercise(
                  id,
                  TemplateExercisesCompanion.insert(
                    templateId: id,
                    exerciseId: ex.id,
                    position: 0,
                    sets: Value(ex.kind == 'distance_time' ? 1 : 3),
                    targetReps: Value(
                        ex.kind == 'weight_reps' || ex.kind == 'reps' ? 10 : null),
                    targetSeconds: Value(ex.kind == 'time' ? 30 : null),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ),
        ],
      ),
    );
  }

  static String _target(TemplateExercise s, String kind) {
    final per = switch (kind) {
      'time' || 'distance_time' =>
        s.targetSeconds == null ? '' : ' × ${formatSeconds(s.targetSeconds!)}',
      _ => s.targetReps == null ? '' : ' × ${s.targetReps}',
    };
    final w = s.targetWeight == null ? '' : ' @ ${formatWeight(s.targetWeight)} kg';
    return '${s.sets} set${s.sets == 1 ? '' : 's'}$per$w';
  }

  Future<void> _editPlan(
      BuildContext context, AppDatabase db, WorkoutTemplate plan) async {
    final name = TextEditingController(text: plan.name);
    final note = TextEditingController(text: plan.note);
    var color = plan.colorValue;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              16, 0, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              TextField(
                  controller: note,
                  decoration: const InputDecoration(labelText: 'Note')),
              const SizedBox(height: 12),
              Wrap(spacing: 10, children: [
                for (final c in routineColors)
                  GestureDetector(
                    onTap: () => setSheet(() => color = c),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(c),
                      child: c == color
                          ? const Icon(Icons.check, size: 18, color: Colors.white)
                          : null,
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    await db.updateWorkoutTemplate(
      plan.id,
      WorkoutTemplatesCompanion(
        name: Value(name.text.trim()),
        note: Value(note.text.trim().isEmpty ? null : note.text.trim()),
        colorValue: Value(color),
      ),
    );
  }

  Future<void> _editSlot(BuildContext context, AppDatabase db,
      TemplateExercise slot, Exercise ex) async {
    final sets = TextEditingController(text: '${slot.sets}');
    final reps = TextEditingController(text: slot.targetReps?.toString() ?? '');
    final secs =
        TextEditingController(text: slot.targetSeconds?.toString() ?? '');
    final weight =
        TextEditingController(text: formatWeight(slot.targetWeight));
    final rest = TextEditingController(text: '${slot.restSeconds}');
    final note = TextEditingController(text: slot.note);
    final timed = ex.kind == 'time' || ex.kind == 'distance_time';

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ex.name, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: sets,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Sets'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: timed ? secs : reps,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                      labelText: timed ? 'Seconds' : 'Reps'),
                ),
              ),
              if (ex.kind == 'weight_reps') ...[
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: weight,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Kg'),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: rest,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Rest between sets (seconds)'),
            ),
            const SizedBox(height: 12),
            TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Note')),
            const SizedBox(height: 16),
            Row(children: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'remove'),
                child: const Text('Remove'),
              ),
              const Spacer(),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, 'save'),
                  child: const Text('Save')),
            ]),
          ],
        ),
      ),
    );
    if (action == 'remove') {
      await db.deleteTemplateExercise(slot.id);
    } else if (action == 'save') {
      await db.updateTemplateExercise(
        slot.id,
        TemplateExercisesCompanion(
          sets: Value((int.tryParse(sets.text) ?? slot.sets).clamp(1, 20)),
          targetReps: Value(int.tryParse(reps.text)),
          targetSeconds: Value(int.tryParse(secs.text)),
          targetWeight:
              Value(double.tryParse(weight.text.replaceAll(',', '.'))),
          restSeconds:
              Value((int.tryParse(rest.text) ?? slot.restSeconds).clamp(0, 900)),
          note: Value(note.text.trim().isEmpty ? null : note.text.trim()),
        ),
      );
    }
  }
}
