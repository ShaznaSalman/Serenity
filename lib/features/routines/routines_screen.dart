import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';
import 'routine_alerts.dart';
import 'routine_editors.dart';
import 'routine_logic.dart';
import 'routine_providers.dart';
import 'routine_templates.dart';

/// All routines, with streaks and a way to add new ones.
class RoutinesScreen extends ConsumerWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider);
    final steps = ref.watch(activeStepsProvider).value ?? const [];
    final done = ref.watch(doneTodayProvider).value ?? const <int>{};
    final streaks = ref.watch(routineStreaksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Routines')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddRoutineSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add routine'),
      ),
      body: routines.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return _EmptyRoutines(onAdd: () => showAddRoutineSheet(context, ref));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              for (final r in list)
                Builder(builder: (context) {
                  final rSteps = steps.where((s) => s.routineId == r.id).toList();
                  final n = rSteps.where((s) => done.contains(s.id)).length;
                  return _RoutineCard(
                    routine: r,
                    stepCount: rSteps.length,
                    doneCount: n,
                    streak: streaks[r.id] ?? 0,
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyRoutines extends StatelessWidget {
  const _EmptyRoutines({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('Build your day',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Start from a ready-made routine and make it your own, '
            'or build one from scratch.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onAdd, child: const Text('Add a routine')),
        ]),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.stepCount,
    required this.doneCount,
    required this.streak,
  });
  final Routine routine;
  final int stepCount;
  final int doneCount;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final color = Color(routine.colorValue);
    final when = routine.anchor != null
        ? anchorText(routine.anchor!, routine.offsetMinutes)
        : routine.timeOfDay != null
            ? formatMinutes(routine.timeOfDay!)
            : null;
    final days = routine.days == 127
        ? 'Every day'
        : [
            for (var i = 0; i < 7; i++)
              if (routine.days & (1 << i) != 0) weekdayLetters[i],
          ].join(' ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/routines/${routine.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withValues(alpha: 0.18),
              child: Text(routine.emoji ?? '✨',
                  style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(routine.name, style: t.titleMedium),
                  Text([
                    '$stepCount steps',
                    days,
                    ?when,
                  ].join(' · '), style: t.bodySmall),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: stepCount == 0 ? 0 : doneCount / stepCount,
                    color: color,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(children: [
              IconButton.filledTonal(
                tooltip: 'Start',
                onPressed: stepCount == 0
                    ? null
                    : () => context.push('/routines/${routine.id}/play'),
                icon: const Icon(Icons.play_arrow),
              ),
              if (streak > 0)
                Text('🔥 $streak', style: t.labelMedium),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Template picker + "start from scratch".
Future<void> showAddRoutineSheet(BuildContext context, WidgetRef ref) async {
  final choice = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text('Add a routine', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Start from scratch'),
              onTap: () => Navigator.pop(ctx, 'blank'),
            ),
          ),
          const SizedBox(height: 8),
          Text('Ready-made', style: Theme.of(ctx).textTheme.labelLarge),
          for (final t in routineTemplates)
            Card(
              child: ListTile(
                leading: Text(t.emoji, style: const TextStyle(fontSize: 28)),
                title: Text(t.name),
                subtitle: Text('${t.description}\n${t.steps.length} steps'),
                isThreeLine: true,
                onTap: () => Navigator.pop(ctx, t),
              ),
            ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final db = ref.read(databaseProvider);
  int id;
  if (choice is RoutineTemplate) {
    id = await installTemplate(db, choice);
  } else {
    final data = await showRoutineEditor(context);
    if (data == null) return;
    id = await db.createRoutine(data, const []);
  }
  if (context.mounted) context.push('/routines/$id');
}

/// One routine: today's checklist, reorder, edit, play.
class RoutineDetailScreen extends ConsumerWidget {
  const RoutineDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routine = ref.watch(routineProvider(id)).value;
    final steps = ref.watch(stepsOfProvider(id)).value ?? const [];
    final done = ref.watch(doneTodayProvider).value ?? const <int>{};
    final prayers = ref.watch(todayPrayerTimesProvider);
    final today = ref.watch(todayProvider);
    final streak = ref.watch(routineStreaksProvider)[id] ?? 0;
    final db = ref.read(databaseProvider);

    if (routine == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final doneCount = steps.where((s) => done.contains(s.id)).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('${routine.emoji ?? ''} ${routine.name}'.trim()),
        actions: [
          IconButton(
            tooltip: 'Routine settings',
            icon: const Icon(Icons.tune),
            onPressed: () async {
              final data = await showRoutineEditor(context, existing: routine);
              if (data != null) {
                await db.updateRoutine(id, data);
                if (data.remind.value) await ensureReminderPermission();
              }
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'reset') {
                for (final s in steps) {
                  await db.setStepDone(s.id, today, false);
                }
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Delete “${routine.name}”?'),
                    content: const Text(
                        'Its steps and history will be removed.'),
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
                  await db.deleteRoutine(id);
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'reset', child: Text('Untick today')),
              PopupMenuItem(value: 'delete', child: Text('Delete routine')),
            ],
          ),
        ],
      ),
      floatingActionButton: steps.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/routines/$id/play'),
              icon: const Icon(Icons.play_arrow),
              label: Text(doneCount == 0 ? 'Start' : 'Continue'),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(children: [
              Expanded(
                child: Text(
                  '$doneCount of ${steps.length} done today'
                  '${streak > 0 ? ' · 🔥 $streak-day streak' : ''}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  final s = await showStepEditor(context);
                  if (s != null) {
                    await db.addStep(id, s);
                    if (s.remind.value) await ensureReminderPermission();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Step'),
              ),
            ]),
          ),
          if (steps.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('No steps yet. Add the first one.',
                  textAlign: TextAlign.center),
            ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: steps.length,
            // newIndex is already adjusted for the removed item.
            onReorderItem: (from, to) {
              final ids = [for (final s in steps) s.id];
              ids.insert(to, ids.removeAt(from));
              db.reorderSteps(ids);
            },
            itemBuilder: (context, i) {
              final s = steps[i];
              final m = effectiveMinutes(
                  timeOfDay: s.timeOfDay,
                  anchor: s.anchor,
                  offsetMinutes: s.offsetMinutes,
                  prayers: prayers);
              final meta = [
                if (m != null) formatMinutes(m),
                if (s.anchor != null) anchorText(s.anchor!, s.offsetMinutes),
                if (s.durationSeconds != null) durationLabel(s.durationSeconds),
                if (s.remind) '🔔',
              ].join(' · ');
              final isDone = done.contains(s.id);
              return ListTile(
                key: ValueKey(s.id),
                leading: Checkbox(
                  value: isDone,
                  onChanged: (v) => db.setStepDone(s.id, today, v ?? false),
                ),
                title: Text(s.title,
                    style: TextStyle(
                        decoration: isDone ? TextDecoration.lineThrough : null)),
                subtitle: Text(
                  [if (meta.isNotEmpty) meta, if (s.note != null) s.note!]
                      .join('\n'),
                ),
                isThreeLine: meta.isNotEmpty && s.note != null,
                trailing: ReorderableDragStartListener(
                  index: i,
                  child: const Icon(Icons.drag_handle),
                ),
                onTap: () => _editStep(context, db, s),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editStep(
      BuildContext context, AppDatabase db, RoutineStep s) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit step'),
            onTap: () => Navigator.pop(ctx, 'edit'),
          ),
          if (s.link != null)
            ListTile(
              leading: const Icon(Icons.open_in_new),
              title: const Text('Open'),
              onTap: () => Navigator.pop(ctx, 'open'),
            ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Delete step'),
            onTap: () => Navigator.pop(ctx, 'delete'),
          ),
        ]),
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case 'edit':
        final data = await showStepEditor(context, existing: s);
        if (data != null) {
          await db.updateStep(s.id, data);
          if (data.remind.value) await ensureReminderPermission();
        }
      case 'open':
        context.push(s.link!);
      case 'delete':
        await db.deleteStep(s.id);
    }
  }
}
