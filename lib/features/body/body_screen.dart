import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';
import '../routines/routine_editors.dart' show routineColors;
import 'body_providers.dart';
import 'plan_screens.dart';
import 'program_library.dart';
import 'program_screens.dart';
import 'workout_logic.dart';
import 'workout_templates.dart';

class BodyScreen extends ConsumerWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeWorkoutProvider).value;
    final plans = ref.watch(workoutTemplatesProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text('Body', style: t.headlineMedium),
            const SizedBox(height: 12),
            if (active != null) ...[
              Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.play_circle_fill, size: 36),
                  title: Text('Resume ${active.name}'),
                  subtitle: Text(
                      'Started ${DateFormat.jm().format(active.startedAt)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/body/workout/${active.id}'),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const _WeekCard(),
            const SizedBox(height: 12),
            const _ProgramCard(),
            Card(
              child: ListTile(
                leading: const Icon(Icons.self_improvement),
                title: const Text('Yoga'),
                subtitle: const Text('Your flows, a session builder, poses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/body/yoga'),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.push('/body/generate'),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Quick workout'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      startWorkoutFlow(context, ref, name: _defaultName()),
                  icon: const Icon(Icons.add),
                  label: const Text('Empty workout'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Text('My plans', style: t.titleMedium)),
              TextButton.icon(
                onPressed: () => _newPlan(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('New plan'),
              ),
            ]),
            ...plans.when(
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text('$e')],
              data: (list) => list.isEmpty
                  ? [const _StarterPlansCard()]
                  : [for (final p in list) _PlanCard(plan: p)],
            ),
            const SizedBox(height: 20),
            Text('Tools', style: t.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Programs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/body/programs'),
                ),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Exercise library'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/body/exercises'),
                ),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Workout history'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/body/workouts'),
                ),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: const Text('Plate calculator'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/body/plates'),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  static String _defaultName() {
    final h = DateTime.now().hour;
    final part = h < 12 ? 'Morning' : (h < 17 ? 'Afternoon' : 'Evening');
    return '$part workout';
  }

  Future<void> _newPlan(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New plan'),
        content: TextField(
          controller: name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'e.g. Push day'),
          onSubmitted: (_) => Navigator.pop(ctx, true),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Create')),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    final count = ref.read(workoutTemplatesProvider).value?.length ?? 0;
    final id = await ref.read(databaseProvider).createWorkoutTemplate(
          WorkoutTemplatesCompanion.insert(
            name: name.text.trim(),
            colorValue: routineColors[count % routineColors.length],
            createdAt: DateTime.now(),
          ),
          const [],
        );
    if (context.mounted) context.push('/body/plans/$id');
  }
}

/// The followed program's next session, or a way into programs.
class _ProgramCard extends ConsumerWidget {
  const _ProgramCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(activeEnrollmentProvider).value;
    final p = e == null ? null : programByKey(e.programKey);
    if (e == null || p == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.flag_outlined),
          title: const Text('Follow a program'),
          subtitle: const Text('Multi-week plans that set your weights'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/body/programs'),
        ),
      );
    }
    return Card(
      child: ListTile(
        leading: const Icon(Icons.flag),
        title: Text(p.name),
        subtitle: Text('Next: ${sessionLabel(p, e.week, e.day)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/body/programs/${p.key}'),
      ),
    );
  }
}

class _StarterPlansCard extends ConsumerWidget {
  const _StarterPlansCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Start with your workout plan',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${starterPlans.length} ready plans: '
              '${starterPlans.map((p) => p.name).join(', ')}. '
              'Edit them any time.',
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () async {
                final db = ref.read(databaseProvider);
                for (final p in starterPlans) {
                  await installPlan(db, p);
                }
              },
              child: const Text('Add starter plans'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({required this.plan});
  final WorkoutTemplate plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(templateExercisesProvider(plan.id)).value ?? const [];
    final color = Color(plan.colorValue);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => context.push('/body/plans/${plan.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(children: [
            Container(
              width: 6,
              height: 44,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plan.name, style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    slots.isEmpty
                        ? 'No exercises yet'
                        : slots.map((s) => s.$2.name).take(4).join(', ') +
                            (slots.length > 4 ? ' +${slots.length - 4}' : ''),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Start',
              onPressed: slots.isEmpty
                  ? null
                  : () => startWorkoutFlow(context, ref,
                      templateId: plan.id, name: plan.name),
              icon: const Icon(Icons.play_arrow),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Last 7 days at a glance.
class _WeekCard extends ConsumerWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sets = ref.watch(weekSetsProvider).value ?? const [];
    final today = ref.watch(todayProvider);
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    final perDay = <DateTime, int>{};
    final workoutIds = <int>{};
    for (final (s, at) in sets) {
      final d = DateTime(at.year, at.month, at.day);
      perDay[d] = (perDay[d] ?? 0) + 1;
      workoutIds.add(s.workoutId);
    }
    final volume = workoutVolume(sets.map((e) => e.$1));
    final maxSets = perDay.values.fold(1, (a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last 7 days', style: t.titleMedium),
            const SizedBox(height: 4),
            Text('${workoutIds.length} workouts · ${sets.length} sets · '
                '${formatWeight(volume)} kg'),
            const SizedBox(height: 12),
            SizedBox(
              height: 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final d in days)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 6 + 30 * ((perDay[d] ?? 0) / maxSets),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: (perDay[d] ?? 0) > 0
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(DateFormat('E').format(d).substring(0, 1),
                              style: t.labelSmall),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
