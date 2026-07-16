import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../motion/motion_view.dart';
import 'body_providers.dart';
import 'exercise_library.dart';
import 'workout_logic.dart';

/// Opens the library as a picker and returns the chosen exercise.
Future<Exercise?> pickExercise(BuildContext context) {
  return Navigator.of(context).push<Exercise>(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const ExerciseLibraryScreen(picking: true),
  ));
}

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key, this.picking = false});
  final bool picking;

  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  String _query = '';
  String? _muscle;
  String? _equipment;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(exercisesProvider).value ?? const <Exercise>[];
    final q = _query.toLowerCase();
    final list = all.where((e) {
      if (q.isNotEmpty && !e.name.toLowerCase().contains(q)) return false;
      if (_muscle != null &&
          e.primaryMuscle != _muscle &&
          !e.secondaryMuscles.split(',').contains(_muscle)) {
        return false;
      }
      if (_equipment != null && e.equipment != _equipment) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.picking ? 'Choose exercise' : 'Exercises'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final ex = await _createExercise(context, ref);
              if (ex != null && widget.picking && context.mounted) {
                Navigator.pop(context, ex);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('New'),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            autofocus: widget.picking,
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Search exercises'),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _FilterMenu(
                label: _muscle == null ? 'Muscle' : muscleLabels[_muscle]!,
                active: _muscle != null,
                options: muscleLabels,
                onSelected: (v) => setState(() => _muscle = v),
              ),
              const SizedBox(width: 8),
              _FilterMenu(
                label: _equipment == null
                    ? 'Equipment'
                    : equipmentLabels[_equipment]!,
                active: _equipment != null,
                options: equipmentLabels,
                onSelected: (v) => setState(() => _equipment = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No exercises match.'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final e = list[i];
                    return ListTile(
                      leading: MotionThumb(e.key, muscle: e.primaryMuscle),
                      title: Text(e.name),
                      subtitle: Text([
                        muscleLabels[e.primaryMuscle] ?? e.primaryMuscle,
                        equipmentLabels[e.equipment] ?? e.equipment,
                        if (!e.builtin) 'Custom',
                      ].join(' · ')),
                      trailing: widget.picking
                          ? IconButton(
                              tooltip: 'About this exercise',
                              icon: const Icon(Icons.info_outline),
                              onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          ExerciseDetailScreen(id: e.id))),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => widget.picking
                          ? Navigator.pop(context, e)
                          : Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ExerciseDetailScreen(id: e.id))),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({
    required this.label,
    required this.active,
    required this.options,
    required this.onSelected,
  });
  final String label;
  final bool active;
  final Map<String, String> options;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(onPressed: () => onSelected(null), child: const Text('Any')),
        for (final e in options.entries)
          MenuItemButton(onPressed: () => onSelected(e.key), child: Text(e.value)),
      ],
      builder: (context, controller, _) => FilterChip(
        label: Text(label),
        selected: active,
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

Future<Exercise?> _createExercise(BuildContext context, WidgetRef ref) async {
  final name = TextEditingController();
  var muscle = 'chest';
  var equipment = 'none';
  var kind = 'weight_reps';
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
            Text('New exercise', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: muscle,
              decoration: const InputDecoration(labelText: 'Main muscle'),
              items: [
                for (final e in muscleLabels.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setSheet(() => muscle = v ?? muscle),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: equipment,
              decoration: const InputDecoration(labelText: 'Equipment'),
              items: [
                for (final e in equipmentLabels.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setSheet(() => equipment = v ?? equipment),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: kind,
              decoration: const InputDecoration(labelText: 'Track'),
              items: [
                for (final e in kindLabels.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setSheet(() => kind = v ?? kind),
            ),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
          ],
        ),
      ),
    ),
  );
  if (ok != true || name.text.trim().isEmpty) return null;
  final db = ref.read(databaseProvider);
  final id = await db.insertExercise(ExercisesCompanion.insert(
    name: name.text.trim(),
    primaryMuscle: muscle,
    equipment: equipment,
    kind: kind,
    builtin: const Value(false),
  ));
  return db.watchExercise(id).first;
}

/// Instructions, records, progress chart and history for one exercise.
class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ex = ref.watch(exerciseProvider(id)).value;
    final history = ref.watch(exerciseHistoryProvider(id)).value ?? const [];
    final t = Theme.of(context).textTheme;
    if (ex == null) return Scaffold(appBar: AppBar());

    final bests = PersonalBests.of(history.map((h) => h.$1));
    final secondary = ex.secondaryMuscles
        .split(',')
        .where((m) => m.isNotEmpty)
        .map((m) => muscleLabels[m] ?? m);

    // Group sets by workout day, newest first.
    final byDay = <DateTime, List<WorkoutSet>>{};
    for (final (s, at) in history) {
      (byDay[at] ??= []).add(s);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: Text(ex.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (hasMotion(ex.key)) ...[
            SizedBox(
              height: 220,
              child: MotionView(ex.key, muscle: ex.primaryMuscle),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(spacing: 8, runSpacing: 4, children: [
            Chip(label: Text(muscleLabels[ex.primaryMuscle] ?? ex.primaryMuscle)),
            for (final m in secondary)
              Chip(label: Text(m), visualDensity: VisualDensity.compact),
            Chip(
                avatar: const Icon(Icons.fitness_center, size: 16),
                label: Text(equipmentLabels[ex.equipment] ?? ex.equipment)),
          ]),
          if (ex.instructions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('How to', style: t.titleMedium),
            const SizedBox(height: 4),
            for (final (i, step) in ex.instructions.split('\n').indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 24, child: Text('${i + 1}.', style: t.labelLarge)),
                  Expanded(child: Text(step)),
                ]),
              ),
          ],
          const SizedBox(height: 16),
          Text('Records', style: t.titleMedium),
          const SizedBox(height: 8),
          if (history.isEmpty)
            const Text('Log this exercise to start tracking records.')
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (bests.weight != null)
                _Stat('Heaviest', '${formatWeight(bests.weight)} kg'),
              if (bests.oneRepMax != null)
                _Stat('Est. 1RM', '${formatWeight(bests.oneRepMax!.roundToDouble())} kg'),
              if (bests.volume != null)
                _Stat('Best set', '${formatWeight(bests.volume)} kg'),
              if (bests.reps != null) _Stat('Most reps', '${bests.reps}'),
              if (bests.seconds != null)
                _Stat('Longest', formatSeconds(bests.seconds!)),
            ]),
          if (days.length >= 2) ...[
            const SizedBox(height: 20),
            Text(_chartTitle(ex.kind), style: t.titleMedium),
            const SizedBox(height: 12),
            SizedBox(height: 200, child: _ProgressChart(byDay: byDay, kind: ex.kind)),
          ],
          if (days.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('History', style: t.titleMedium),
            for (final d in days.take(30))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(DateFormat('EEE d MMM yyyy').format(d)),
                subtitle: Text(byDay[d]!.map((s) => describeSet(s, ex.kind)).join('\n')),
              ),
          ],
        ],
      ),
    );
  }

  static String _chartTitle(String kind) => switch (kind) {
        'weight_reps' => 'Estimated 1RM per workout (kg)',
        'reps' => 'Best reps per workout',
        'time' => 'Longest set per workout (s)',
        _ => 'Distance per workout (km)',
      };
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ]),
    );
  }
}

class _ProgressChart extends StatelessWidget {
  const _ProgressChart({required this.byDay, required this.kind});
  final Map<DateTime, List<WorkoutSet>> byDay;
  final String kind;

  double? _valueFor(List<WorkoutSet> sets) {
    final working = sets.where((s) => s.setType != 'warmup');
    double? best;
    for (final s in working) {
      final v = switch (kind) {
        'weight_reps' => estimateOneRepMax(s.weight, s.reps),
        'reps' => s.reps?.toDouble(),
        'time' => s.seconds?.toDouble(),
        _ => s.distanceKm,
      };
      if (v != null && (best == null || v > best)) best = v;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final days = byDay.keys.toList()..sort();
    final points = <FlSpot>[];
    for (final (i, d) in days.indexed) {
      final v = _valueFor(byDay[d]!);
      if (v != null) points.add(FlSpot(i.toDouble(), v));
    }
    if (points.length < 2) {
      return const Center(child: Text('Not enough data yet.'));
    }
    return LineChart(LineChartData(
      gridData: const FlGridData(drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: (points.length / 4).ceilToDouble().clamp(1, 1000),
            getTitlesWidget: (v, _) {
              final i = v.round();
              if (i < 0 || i >= days.length) return const SizedBox.shrink();
              return Text(DateFormat('d/M').format(days[i]),
                  style: Theme.of(context).textTheme.labelSmall);
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: points,
          isCurved: true,
          preventCurveOverShooting: true,
          color: scheme.primary,
          barWidth: 3,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
              show: true, color: scheme.primary.withValues(alpha: 0.12)),
        ),
      ],
    ));
  }
}
