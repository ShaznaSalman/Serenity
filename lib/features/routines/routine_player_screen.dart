import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/voice.dart';
import '../faith/faith_providers.dart';
import '../motion/motion_view.dart';
import '../motion/moves.dart';
import 'routine_editors.dart' show durationLabel;
import 'routine_providers.dart';

/// Plays a routine one step at a time.
class RoutinePlayerScreen extends ConsumerStatefulWidget {
  const RoutinePlayerScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<RoutinePlayerScreen> createState() =>
      _RoutinePlayerScreenState();
}

class _RoutinePlayerScreenState extends ConsumerState<RoutinePlayerScreen> {
  int? _index; // null until steps load
  int _remaining = 0;
  bool _running = false;
  bool _finished = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<RoutineStep> get _steps =>
      ref.read(stepsOfProvider(widget.id)).value ?? const [];

  /// Starts at the first step not yet done today.
  void _init(List<RoutineStep> steps, Set<int> done) {
    final first = steps.indexWhere((s) => !done.contains(s.id));
    _goTo(first < 0 ? 0 : first, steps);
  }

  void _goTo(int i, [List<RoutineStep>? steps]) {
    final list = steps ?? _steps;
    _timer?.cancel();
    setState(() {
      _index = i;
      _remaining = list[i].durationSeconds ?? 0;
      _running = false;
    });
    final step = list[i];
    ref.read(voiceCoachProvider).say(step.durationSeconds == null
        ? step.title
        : '${step.title}. ${spokenDuration(step.durationSeconds!)}');
    if (_remaining > 0) _toggleTimer();
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        ref.read(voiceCoachProvider).say("Time's up");
        setState(() {
          _remaining = 0;
          _running = false;
        });
      } else {
        setState(() => _remaining--);
      }
    });
  }

  Future<void> _complete({required bool done}) async {
    final steps = _steps;
    final step = steps[_index!];
    if (done) {
      HapticFeedback.mediumImpact();
      await ref
          .read(databaseProvider)
          .setStepDone(step.id, ref.read(todayProvider), true);
    }
    if (_index! + 1 < steps.length) {
      _goTo(_index! + 1);
    } else {
      _timer?.cancel();
      ref.read(voiceCoachProvider).say('Well done. Routine complete.');
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routine = ref.watch(routineProvider(widget.id)).value;
    final stepsAsync = ref.watch(stepsOfProvider(widget.id));
    final done = ref.watch(doneTodayProvider);
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    final steps = stepsAsync.value;
    if (routine == null || steps == null || done.value == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (steps.isEmpty) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('No steps yet.')));
    }
    if (_index == null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _init(steps, done.value!));
      return const Scaffold(body: SizedBox.shrink());
    }
    final color = Color(routine.colorValue);

    if (_finished) {
      final streak = ref.watch(routineStreaksProvider)[widget.id] ?? 0;
      final doneCount = steps.where((s) => done.value!.contains(s.id)).length;
      return Scaffold(
        backgroundColor: color.withValues(alpha: 0.12),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(routine.emoji ?? '✨', style: const TextStyle(fontSize: 72))
                    .animate()
                    .scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 16),
                Text(
                    doneCount == steps.length
                        ? '${routine.name} complete'
                        : 'End of ${routine.name}',
                    textAlign: TextAlign.center,
                    style: t.headlineSmall),
                const SizedBox(height: 8),
                Text('$doneCount of ${steps.length} steps done today'),
                if (streak > 0) ...[
                  const SizedBox(height: 8),
                  Text('🔥 $streak-day streak', style: t.titleMedium),
                ],
                const SizedBox(height: 32),
                FilledButton(
                    onPressed: () => context.pop(), child: const Text('Close')),
              ]),
            ),
          ),
        ),
      );
    }

    final i = _index!.clamp(0, steps.length - 1);
    final step = steps[i];
    final total = step.durationSeconds ?? 0;
    final isDone = done.value!.contains(step.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(routine.name),
        actions: const [VoiceToggleButton()],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (i + 1) / steps.length,
            color: color,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Text('Step ${i + 1} of ${steps.length}', style: t.labelLarge),
            if (hasMotion(moveKeyForStep(step.title)))
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: MotionView(moveKeyForStep(step.title)),
                ),
              )
            else
              const Spacer(),
            Text(step.title,
                    textAlign: TextAlign.center,
                    style: t.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800))
                .animate(key: ValueKey(step.id))
                .fadeIn(duration: 300.ms)
                .slideX(begin: 0.1, end: 0),
            if (step.note != null) ...[
              const SizedBox(height: 12),
              Text(step.note!,
                  textAlign: TextAlign.center, style: t.bodyLarge),
            ],
            const SizedBox(height: 32),
            if (total > 0)
              GestureDetector(
                onTap: _toggleTimer,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(fit: StackFit.expand, children: [
                    CircularProgressIndicator(
                      value: total == 0 ? 0 : 1 - _remaining / total,
                      strokeWidth: 10,
                      color: color,
                      backgroundColor: scheme.surfaceContainerHighest,
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(
                          '${_remaining ~/ 60}:${(_remaining % 60).toString().padLeft(2, '0')}',
                          style: t.displaySmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Icon(_running ? Icons.pause : Icons.play_arrow),
                      ]),
                    ),
                  ]),
                ),
              )
            else if (isDone)
              Icon(Icons.check_circle, size: 64, color: color),
            if (total > 0) ...[
              const SizedBox(height: 8),
              Text(durationLabel(total), style: t.bodySmall),
            ],
            if (step.link != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.push(step.link!),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open'),
              ),
            ],
            const Spacer(),
            Row(children: [
              IconButton(
                tooltip: 'Previous',
                onPressed: i == 0 ? null : () => _goTo(i - 1),
                icon: const Icon(Icons.skip_previous),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: color),
                  onPressed: () => _complete(done: true),
                  icon: const Icon(Icons.check),
                  label: const Text('Done'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => _complete(done: false),
                child: const Text('Skip'),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
