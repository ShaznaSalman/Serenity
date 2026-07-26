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
