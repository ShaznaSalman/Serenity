import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/voice.dart';
import '../body/workout_logic.dart' show formatSeconds;
import '../faith/faith_providers.dart';
import '../motion/motion_view.dart';
import 'yoga_builder.dart';
import 'yoga_library.dart';

final yogaSessionsProvider = StreamProvider<List<YogaSession>>((ref) {
  return ref.watch(databaseProvider).watchYogaSessions();
});

final savedYogaFlowsProvider = StreamProvider<List<SavedYogaFlow>>((ref) {
  return ref.watch(databaseProvider).watchSavedYogaFlows();
});

String flowToJson(YogaFlow f) =>
    jsonEncode([for (final s in f.steps) s.toJson()]);

YogaFlow flowFromSaved(SavedYogaFlow s) => YogaFlow(
      'saved_${s.id}',
      s.name,
      'Saved session',
      [
        for (final j in jsonDecode(s.steps) as List)
          FlowStep.fromJson((j as Map).cast<String, Object?>()),
      ],
      style: s.style,
    );

String minutesLabel(int seconds) {
  final m = (seconds / 60).round();
  return m < 1 ? '${seconds}s' : '$m min';
}

// ------------------------------------------------------------------ Hub

class YogaScreen extends ConsumerWidget {
  const YogaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(yogaSessionsProvider).value ?? const [];
    final saved = ref.watch(savedYogaFlowsProvider).value ?? const [];
    final today = ref.watch(todayProvider);
    final weekStart = today.subtract(const Duration(days: 6));
    final weekSecs = sessions
        .where((s) => !s.createdAt.isBefore(weekStart))
        .fold(0, (a, s) => a + s.seconds);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Yoga')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text('${minutesLabel(weekSecs)} of yoga in the last 7 days',
              style: t.bodyLarge),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.auto_awesome, size: 32),
              title: const Text('Build a session'),
              subtitle: const Text('Pick length, style and focus'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/body/yoga/build'),
            ),
          ),
          const SizedBox(height: 16),
          Text('My sessions', style: t.titleMedium),
          for (final f in myYogaFlows)
            Card(
              margin: const EdgeInsets.only(top: 8),
              child: ListTile(
                title: Text(f.name),
                subtitle: Text('${minutesLabel(f.seconds)} · ${f.description}'),
                trailing: const Icon(Icons.play_circle_outline),
                onTap: () => context.push('/body/yoga/flows/${f.key}'),
              ),
            ),
          if (saved.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Saved', style: t.titleMedium),
            for (final s in saved)
              Card(
                margin: const EdgeInsets.only(top: 8),
                child: ListTile(
                  title: Text(s.name),
                  subtitle: Text(minutesLabel(flowFromSaved(s).seconds)),
                  onTap: () => context.push('/body/yoga/saved/${s.id}'),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        ref.read(databaseProvider).deleteSavedYogaFlow(s.id),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Pose dictionary'),
              subtitle: Text('${yogaPoses.length} poses and exercises'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/body/yoga/poses'),
            ),
          ),
          if (sessions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Recent', style: t.titleMedium),
            for (final s in sessions.take(10))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.self_improvement),
                title: Text(s.title),
                subtitle: Text(
                    '${DateFormat('EEE d MMM, h:mm a').format(s.createdAt)} · '
                    '${minutesLabel(s.seconds)}'),
              ),
          ],
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Builder

class YogaBuilderScreen extends ConsumerStatefulWidget {
  const YogaBuilderScreen({super.key});

  @override
  ConsumerState<YogaBuilderScreen> createState() => _YogaBuilderScreenState();
}

class _YogaBuilderScreenState extends ConsumerState<YogaBuilderScreen> {
  int _minutes = 20;
  String _style = 'hatha';
  final _focus = <String>{};
  bool _beginner = true;
  int _seed = DateTime.now().millisecondsSinceEpoch;
  YogaFlow? _flow;

  void _build() => setState(() {
        _seed++;
        _flow = buildYogaSession(
          minutes: _minutes,
          style: _style,
          focus: _focus,
          beginner: _beginner,
          seed: _seed,
        );
      });

  Future<void> _save() async {
    final f = _flow;
    if (f == null) return;
    final name = TextEditingController(text: f.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save session'),
        content: TextField(controller: name, autofocus: true),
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
    if (ok != true || name.text.trim().isEmpty) return;
    await ref
        .read(databaseProvider)
        .saveYogaFlow(name.text.trim(), f.style, flowToJson(f));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Saved to Yoga')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final flow = _flow;
    return Scaffold(
      appBar: AppBar(title: const Text('Build a session')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Length', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final m in const [10, 20, 30, 45, 60])
              ChoiceChip(
                label: Text('$m min'),
                selected: _minutes == m,
                onSelected: (_) => setState(() => _minutes = m),
              ),
          ]),
          const SizedBox(height: 16),
          Text('Style', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final e in yogaStyleLabels.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: _style == e.key,
                onSelected: (_) => setState(() => _style = e.key),
              ),
          ]),
          Text(
            switch (_style) {
              'vinyasa' => 'Flowing: short holds linked with plank, cobra and down dog.',
              'hatha' => 'Steady: standing and floor poses held for several breaths.',
              'yin' => 'Slow: passive floor poses held around 3 minutes.',
              _ => 'Gentle: fully supported poses for deep rest.',
            },
            style: t.bodySmall,
          ),
          const SizedBox(height: 16),
          Text('Focus (optional)', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final e in yogaFocusLabels.entries)
              FilterChip(
                label: Text(e.value),
                selected: _focus.contains(e.key),
                onSelected: (on) => setState(
                    () => on ? _focus.add(e.key) : _focus.remove(e.key)),
              ),
          ]),
          if (_style == 'vinyasa' || _style == 'hatha')
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Beginner-friendly'),
              subtitle: const Text('Leaves out the hardest poses'),
              value: _beginner,
              onChanged: (v) => setState(() => _beginner = v),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _build,
            icon: Icon(flow == null ? Icons.auto_awesome : Icons.shuffle),
            label: Text(flow == null ? 'Build my session' : 'Shuffle'),
          ),
          if (flow != null) ...[
            const SizedBox(height: 20),
            Text('${flow.name} · ${minutesLabel(flow.seconds)}',
                style: t.titleMedium),
            const SizedBox(height: 8),
            FlowPreview(flow: flow),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                    onPressed: _save, child: const Text('Save')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.push('/body/yoga/play', extra: flow),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                ),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

/// Compact list of a flow's poses, merging left/right pairs.
class FlowPreview extends StatelessWidget {
  const FlowPreview({super.key, required this.flow});
  final YogaFlow flow;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[];
    for (var i = 0; i < flow.steps.length; i++) {
      final s = flow.steps[i];
      final pose = yogaPoseByKey[s.pose];
      final name = pose?.name ?? s.pose;
      if (s.side == 'right' &&
          i + 1 < flow.steps.length &&
          flow.steps[i + 1].pose == s.pose &&
          flow.steps[i + 1].side == 'left') {
        rows.add((name, '${formatSeconds(s.seconds)} each side'));
        i++;
      } else {
        rows.add((name, formatSeconds(s.seconds)));
      }
    }
    return Column(children: [
      for (final (name, time) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            const Icon(Icons.circle, size: 6),
            const SizedBox(width: 10),
            Expanded(child: Text(name)),
            Text(time, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
    ]);
  }
}

// ---------------------------------------------------------------- Player

/// Plays a flow pose by pose, advancing automatically.
class YogaPlayerScreen extends ConsumerStatefulWidget {
  const YogaPlayerScreen({super.key, required this.flow});
  final YogaFlow flow;

  @override
  ConsumerState<YogaPlayerScreen> createState() => _YogaPlayerScreenState();
}

class _YogaPlayerScreenState extends ConsumerState<YogaPlayerScreen> {
  int _i = 0;
  int _left = 0;
  bool _paused = false;
  bool _done = false;
  bool _logged = false;
  int _practised = 0;
  Timer? _timer;
  late final AppDatabase _db;
  late final VoiceCoach _voice;

  List<FlowStep> get _steps => widget.flow.steps;

  @override
  void initState() {
    super.initState();
    _db = ref.read(databaseProvider);
    _voice = ref.read(voiceCoachProvider);
    WakelockPlus.enable().catchError((_) {});
    _enter(0);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable().catchError((_) {});
    _voice.stop();
    // Leaving early still counts if at least a minute was practised.
    if (!_done && _practised >= 60) _log();
    super.dispose();
  }

  void _log() {
    if (_logged) return;
    _logged = true;
    _db.logYogaSession(widget.flow.name, widget.flow.style, _practised);
  }

  void _enter(int i) {
    final s = _steps[i];
    final pose = yogaPoseByKey[s.pose];
    final prev = i > 0 ? _steps[i - 1] : null;
    setState(() {
      _i = i;
      _left = s.seconds;
    });
    final name = pose?.name ?? s.pose;
    final sameAsBefore = prev != null && prev.pose == s.pose;
    final String speech;
    if (sameAsBefore && s.side != null && s.side != prev.side) {
      speech = 'Switch to the ${s.side} side';
    } else if (s.seconds < 15) {
      speech = name;
    } else {
      speech = [
        name,
        if (s.side != null) '${s.side} side',
        if (pose?.breath != null) pose!.breath!,
      ].join('. ');
    }
    _voice.say(speech);
  }

  void _tick() {
    if (_paused || _done || !mounted) return;
    _practised++;
    if (_left > 1) {
      setState(() => _left--);
      return;
    }
    if (_i + 1 < _steps.length) {
      HapticFeedback.lightImpact();
      _enter(_i + 1);
    } else {
      HapticFeedback.heavyImpact();
      _voice.say('Session complete. Well done.');
      _log();
      setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    if (_done) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('🧘', style: TextStyle(fontSize: 72))
                    .animate()
                    .scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 12),
                Text('Session complete', style: t.headlineSmall),
                Text('${widget.flow.name} · ${minutesLabel(_practised)}'),
                const SizedBox(height: 24),
                FilledButton(
                    onPressed: () => context.pop(), child: const Text('Close')),
              ]),
            ),
          ),
        ),
      );
    }

    final s = _steps[_i];
    final pose = yogaPoseByKey[s.pose];
    final next = _i + 1 < _steps.length ? _steps[_i + 1] : null;
    final nextPose = next == null ? null : yogaPoseByKey[next.pose];
    final remainingTotal =
        _left + _steps.skip(_i + 1).fold<int>(0, (a, x) => a + x.seconds);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.flow.name),
        actions: const [VoiceToggleButton()],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(value: (_i + 1) / _steps.length),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(children: [
            Text('${_i + 1} of ${_steps.length} · '
                '${formatSeconds(remainingTotal)} left', style: t.labelLarge),
            const SizedBox(height: 8),
            Expanded(
              child: MotionView(s.pose, mirror: s.side == 'left'),
            ),
            const SizedBox(height: 8),
            Text(pose?.name ?? s.pose,
                    textAlign: TextAlign.center,
                    style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800))
                .animate(key: ValueKey('$_i'))
                .fadeIn(duration: 300.ms),
            if (pose?.sanskrit != null)
              Text(pose!.sanskrit!,
                  style: t.titleSmall?.copyWith(fontStyle: FontStyle.italic)),
            if (s.side != null) ...[
              const SizedBox(height: 8),
              Chip(label: Text('${s.side![0].toUpperCase()}${s.side!.substring(1)} side')),
            ],
            if (s.note != null) ...[
              const SizedBox(height: 6),
              Text(s.note!, textAlign: TextAlign.center, style: t.bodyLarge),
            ],
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() => _paused = !_paused),
              child: SizedBox(
                width: 120,
                height: 120,
                child: Stack(fit: StackFit.expand, children: [
                  CircularProgressIndicator(
                    value: 1 - _left / s.seconds,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                  Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(formatSeconds(_left),
                          style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Icon(_paused ? Icons.play_arrow : Icons.pause),
                    ]),
                  ),
                ]),
              ),
            ),
            if (pose?.breath != null) ...[
              const SizedBox(height: 8),
              Text(pose!.breath!, textAlign: TextAlign.center, style: t.titleSmall),
            ],
            if (pose != null)
              TextButton(
                onPressed: () => showPoseSheet(context, pose),
                child: const Text('How to do it'),
              ),
            if (next != null)
              Text('Next: ${nextPose?.name ?? next.pose}'
                  '${next.side != null ? ' (${next.side})' : ''}',
                  style: t.bodyMedium),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton.outlined(
                tooltip: 'Previous',
                onPressed: _i == 0 ? null : () => _enter(_i - 1),
                icon: const Icon(Icons.skip_previous),
              ),
              const SizedBox(width: 16),
              IconButton.filled(
                iconSize: 36,
                tooltip: _paused ? 'Resume' : 'Pause',
                onPressed: () => setState(() => _paused = !_paused),
                icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
              ),
              const SizedBox(width: 16),
              IconButton.outlined(
                tooltip: 'Next pose',
                onPressed: () {
                  if (_i + 1 < _steps.length) {
                    _enter(_i + 1);
                  } else {
                    _log();
                    setState(() => _done = true);
                  }
                },
                icon: const Icon(Icons.skip_next),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Plays one of the user's built-in sessions by key.
class YogaFlowRoute extends StatelessWidget {
  const YogaFlowRoute({super.key, required this.flowKey});
  final String flowKey;

  @override
  Widget build(BuildContext context) {
    final f = myFlowByKey(flowKey);
    if (f == null) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('Session not found')));
    }
    return YogaPlayerScreen(flow: f);
  }
}

/// Plays a saved session by id.
class SavedYogaFlowRoute extends ConsumerWidget {
  const SavedYogaFlowRoute({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedYogaFlowsProvider).value;
    final s = saved?.where((x) => x.id == id).firstOrNull;
    if (saved == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (s == null) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('Session not found')));
    }
    return YogaPlayerScreen(flow: flowFromSaved(s));
  }
}

// ------------------------------------------------------------ Dictionary

class PoseDictionaryScreen extends StatefulWidget {
  const PoseDictionaryScreen({super.key});

  @override
  State<PoseDictionaryScreen> createState() => _PoseDictionaryScreenState();
}

class _PoseDictionaryScreenState extends State<PoseDictionaryScreen> {
  String _query = '';
  String? _focus;

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final list = yogaPoses.where((p) {
      if (q.isNotEmpty &&
          !p.name.toLowerCase().contains(q) &&
          !(p.sanskrit ?? '').toLowerCase().contains(q)) {
        return false;
      }
      if (_focus != null && !p.focus.contains(_focus)) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('Pose dictionary')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search in English or Sanskrit'),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final e in yogaFocusLabels.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(e.value),
                    selected: _focus == e.key,
                    onSelected: (on) => setState(() => _focus = on ? e.key : null),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i];
              return ListTile(
                leading: MotionThumb(p.key),
                title: Text(p.name),
                subtitle: p.sanskrit == null ? null : Text(p.sanskrit!),
                trailing: Text('●' * p.intensity,
                    style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                onTap: () => showPoseSheet(context, p),
              );
            },
          ),
        ),
      ]),
    );
  }
}

void showPoseSheet(BuildContext context, YogaPose p) {
  final t = Theme.of(context).textTheme;
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: MotionView(p.key),
            ),
            const SizedBox(height: 8),
            Text(p.name, style: t.headlineSmall),
            if (p.sanskrit != null)
              Text(p.sanskrit!,
                  style: t.titleSmall?.copyWith(fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 4, children: [
              for (final f in p.focus)
                Chip(label: Text(yogaFocusLabels[f] ?? f),
                    visualDensity: VisualDensity.compact),
              if (p.sided)
                const Chip(label: Text('Both sides'),
                    visualDensity: VisualDensity.compact),
              Chip(
                  label: Text(['Gentle', 'Moderate', 'Strong'][p.intensity - 1]),
                  visualDensity: VisualDensity.compact),
            ]),
            const SizedBox(height: 12),
            for (final (i, step) in p.steps.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 24, child: Text('${i + 1}.', style: t.labelLarge)),
                  Expanded(child: Text(step)),
                ]),
              ),
            if (p.breath != null) ...[
              const SizedBox(height: 8),
              Text('Breath: ${p.breath}', style: t.bodyMedium),
            ],
          ],
        ),
      ),
    ),
  );
}
