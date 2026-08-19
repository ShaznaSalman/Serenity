import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'body_providers.dart';
import 'program_library.dart';
import 'workout_logic.dart';

final activeEnrollmentProvider = StreamProvider<ProgramEnrollment?>((ref) {
  return ref.watch(databaseProvider).watchActiveEnrollment();
});

final oneRepMaxesProvider = StreamProvider<Map<int, double>>((ref) {
  return ref.watch(databaseProvider).watchOneRepMaxes();
});

/// Library exercises by key.
final exercisesByKeyProvider = Provider<Map<String, Exercise>>((ref) {
  final list = ref.watch(exercisesProvider).value ?? const [];
  return {for (final e in list) if (e.key != null) e.key!: e};
});

/// 1RMs keyed by exercise key (what [prescribe] expects).
final oneRepMaxesByKeyProvider = Provider<Map<String, double>>((ref) {
  final byId = ref.watch(oneRepMaxesProvider).value ?? const {};
  final byKey = ref.watch(exercisesByKeyProvider);
  return {
    for (final e in byKey.entries)
      e.key: ?byId[e.value.id],
  };
});

class ProgramsScreen extends ConsumerWidget {
  const ProgramsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeEnrollmentProvider).value;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Programs')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Structured multi-week plans. Follow one at a time; Serenity '
              'tells you what to do each session.',
              style: t.bodyMedium),
          const SizedBox(height: 12),
          for (final p in programLibrary)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => context.push('/body/programs/${p.key}'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(p.name, style: t.titleMedium)),
                        if (active?.programKey == p.key)
                          const Chip(label: Text('Following')),
                      ]),
                      Text('${p.weeks} weeks · ${p.days.length} days/week · '
                          '${p.level}'),
                      Text('Equipment: ${p.equipment}', style: t.bodySmall),
                      const SizedBox(height: 6),
                      Text(p.summary),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProgramDetailScreen extends ConsumerWidget {
  const ProgramDetailScreen({super.key, required this.programKey});
  final String programKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = programByKey(programKey);
    final active = ref.watch(activeEnrollmentProvider).value;
    final exByKey = ref.watch(exercisesByKeyProvider);
    final maxes = ref.watch(oneRepMaxesByKeyProvider);
    final t = Theme.of(context).textTheme;
    if (p == null) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('Program not found')));
    }
    final enrolled = active?.programKey == p.key ? active : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          if (enrolled != null)
            PopupMenuButton<String>(
              onSelected: (v) async {
                final db = ref.read(databaseProvider);
                switch (v) {
                  case 'maxes':
                    await _editMaxes(context, ref, p);
                  case 'skip':
                    await db.skipProgramSession(enrolled.id);
                  case 'leave':
                    await db.leaveProgram(enrolled.id);
                }
              },
              itemBuilder: (_) => [
                if (p.mainLifts.isNotEmpty)
                  const PopupMenuItem(value: 'maxes', child: Text('Edit my maxes')),
                const PopupMenuItem(value: 'skip', child: Text('Skip this session')),
                const PopupMenuItem(value: 'leave', child: Text('Leave program')),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(p.summary),
          const SizedBox(height: 4),
          Text('${p.weeks} weeks · ${p.days.length} days/week · ${p.level} · '
              '${p.equipment}', style: t.bodySmall),
          const SizedBox(height: 16),
          if (enrolled != null) ...[
            _NextSession(program: p, enrollment: enrolled),
            const SizedBox(height: 16),
          ] else ...[
            FilledButton.icon(
              onPressed: () => _enroll(context, ref, p, active),
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Start this program'),
            ),
            const SizedBox(height: 16),
          ],
          if (p.mainLifts.isNotEmpty) ...[
            Text('Main lifts', style: t.titleMedium),
            const SizedBox(height: 4),
            Text('Weights are a % of your training max: '
                '${(trainingMaxFraction * 100).round()} % of your one-rep max.',
                style: t.bodySmall),
            for (final k in p.mainLifts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(exByKey[k]?.name ?? k),
                trailing: Text(maxes[k] == null
                    ? 'No max set'
                    : '1RM ${formatWeight(maxes[k])} kg'),
              ),
            const SizedBox(height: 12),
          ],
          Text('The plan', style: t.titleMedium),
          for (var w = 0; w < p.weeks; w++)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              initiallyExpanded: enrolled != null && enrolled.week == w,
              title: Text('Week ${w + 1}${p.isDeload(w) ? ' · recovery' : ''}'),
              children: [
                for (var d = 0; d < p.days.length; d++)
                  _SessionPreview(
                    title: sessionLabel(p, w, d),
                    items: prescribe(p, w, d, maxes),
                    exByKey: exByKey,
                    done: enrolled != null &&
                        (w < enrolled.week ||
                            (w == enrolled.week && d < enrolled.day)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _enroll(BuildContext context, WidgetRef ref, ProgramDef p,
      ProgramEnrollment? other) async {
    if (other != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Switch program?'),
          content: Text('You’re following '
              '${programByKey(other.programKey)?.name ?? 'another program'}. '
              'Starting this one ends it.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Switch')),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    if (p.mainLifts.isNotEmpty) {
      final saved = await _editMaxes(context, ref, p);
      if (!saved) return;
    }
    await ref.read(databaseProvider).enrollInProgram(p.key);
  }

  /// Asks for 1RMs of the program's main lifts, pre-filled from saved
  /// maxes or the best estimate in the user's history. Returns true if saved.
  Future<bool> _editMaxes(
      BuildContext context, WidgetRef ref, ProgramDef p) async {
    final db = ref.read(databaseProvider);
    final exByKey = ref.read(exercisesByKeyProvider);
    final saved = ref.read(oneRepMaxesByKeyProvider);
    final controllers = <String, TextEditingController>{};
    for (final k in p.mainLifts) {
      var guess = saved[k];
      if (guess == null && exByKey[k] != null) {
        final history = await db.watchHistoryOf(exByKey[k]!.id).first;
        guess = PersonalBests.of(history.map((h) => h.$1)).oneRepMax;
      }
      controllers[k] = TextEditingController(
          text: guess == null ? '' : formatWeight(roundTo(guess)));
    }
    if (!context.mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your one-rep maxes'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('The heaviest you could lift once with good form. '
                'A careful guess is fine; you can change these any time.'),
            const SizedBox(height: 12),
            for (final k in p.mainLifts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: controllers[k],
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                      labelText: exByKey[k]?.name ?? k, suffixText: 'kg'),
                ),
              ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return false;
    for (final e in controllers.entries) {
      final kg = double.tryParse(e.value.text.replaceAll(',', '.'));
      final ex = exByKey[e.key];
      if (kg != null && kg > 0 && ex != null) await db.setOneRepMax(ex.id, kg);
    }
    return true;
  }
}

class _NextSession extends ConsumerWidget {
  const _NextSession({required this.program, required this.enrollment});
  final ProgramDef program;
  final ProgramEnrollment enrollment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exByKey = ref.watch(exercisesByKeyProvider);
    final maxes = ref.watch(oneRepMaxesByKeyProvider);
    final active = ref.watch(activeWorkoutProvider).value;
    final w = enrollment.week, d = enrollment.day;
    final items = prescribe(program, w, d, maxes);
    final done = w * program.days.length + d;
    final pendingOpen =
        active != null && active.id == enrollment.pendingWorkoutId;

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Next session', style: Theme.of(context).textTheme.labelLarge),
            Text(sessionLabel(program, w, d),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: done / program.sessions,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
            ),
            Text('$done of ${program.sessions} sessions done',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            for (final rx in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('• ${exByKey[rx.key]?.name ?? rx.key}: ${describeRx(rx)}'),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                if (pendingOpen) {
                  context.push('/body/workout/${active.id}');
                  return;
                }
                if (active != null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Finish or discard the workout in '
                          'progress first.')));
                  return;
                }
                final db = ref.read(databaseProvider);
                final list = [
                  for (final rx in items)
                    if (exByKey[rx.key] case final ex?) (ex.id, rx),
                ];
                final id = await db.startProgramSession(
                    enrollment.id, sessionLabel(program, w, d), list);
                if (context.mounted) context.push('/body/workout/$id');
              },
              icon: Icon(pendingOpen ? Icons.play_circle : Icons.play_arrow),
              label: Text(pendingOpen ? 'Resume session' : 'Start session'),
            ),
          ],
        ),
      ),
    );
  }
}

String describeRx(Prescription rx) {
  final per = rx.seconds != null ? formatSeconds(rx.seconds!) : '${rx.reps}';
  final load = rx.weight != null
      ? ' @ ${formatWeight(rx.weight)} kg'
      : (rx.percent != null ? ' @ ${formatPercent(rx.percent!)} TM' : '');
  return '${rx.sets} × $per$load';
}

/// 0.7 -> "70 %", 0.725 -> "72.5 %" (tolerant of float error).
String formatPercent(double fraction) {
  final pct = fraction * 100;
  final whole = (pct - pct.round()).abs() < 1e-6;
  return '${whole ? pct.round() : pct.toStringAsFixed(1)} %';
}

class _SessionPreview extends StatelessWidget {
  const _SessionPreview({
    required this.title,
    required this.items,
    required this.exByKey,
    required this.done,
  });
  final String title;
  final List<Prescription> items;
  final Map<String, Exercise> exByKey;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 8),
      leading: Icon(done ? Icons.check_circle : Icons.circle_outlined,
          color: done ? Theme.of(context).colorScheme.primary : null),
      title: Text(title),
      subtitle: Text(items
          .map((rx) => '${exByKey[rx.key]?.name ?? rx.key}: ${describeRx(rx)}')
          .join('\n')),
    );
  }
}
