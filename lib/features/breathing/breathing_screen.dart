import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

class _BreathPhase {
  const _BreathPhase(this.label, this.seconds, this.from, this.to);
  final String label;
  final int seconds;
  final double from;
  final double to;
}

enum BreathingTechnique { box, relax478 }

const _techniques = <BreathingTechnique, List<_BreathPhase>>{
  BreathingTechnique.box: [
    _BreathPhase('Breathe in', 4, 0.55, 1.0),
    _BreathPhase('Hold', 4, 1.0, 1.0),
    _BreathPhase('Breathe out', 4, 1.0, 0.55),
    _BreathPhase('Hold', 4, 0.55, 0.55),
  ],
  BreathingTechnique.relax478: [
    _BreathPhase('Breathe in', 4, 0.55, 1.0),
    _BreathPhase('Hold', 7, 1.0, 1.0),
    _BreathPhase('Breathe out', 8, 1.0, 0.55),
  ],
};

extension on BreathingTechnique {
  String get label =>
      this == BreathingTechnique.box ? 'Box · 4-4-4-4' : 'Relax · 4-7-8';
  String get id => this == BreathingTechnique.box ? 'box' : '4-7-8';
}

class BreathingScreen extends ConsumerStatefulWidget {
  const BreathingScreen({super.key});

  @override
  ConsumerState<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends ConsumerState<BreathingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  BreathingTechnique _technique = BreathingTechnique.box;
  int _phaseIndex = 0;
  bool _running = false;
  final _stopwatch = Stopwatch();

  List<_BreathPhase> get _phases => _techniques[_technique]!;
  _BreathPhase get _phase => _phases[_phaseIndex];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _running) {
      setState(() => _phaseIndex = (_phaseIndex + 1) % _phases.length);
      _runPhase();
    }
  }

  void _runPhase() {
    _controller
      ..duration = Duration(seconds: _phase.seconds)
      ..forward(from: 0);
  }

  void _start() {
    setState(() {
      _running = true;
      _phaseIndex = 0;
    });
    _stopwatch
      ..reset()
      ..start();
    _runPhase();
  }

  Future<void> _stop() async {
    _controller.stop();
    _stopwatch.stop();
    final seconds = _stopwatch.elapsed.inSeconds;
    setState(() => _running = false);
    if (seconds >= 10) {
      await ref.read(databaseProvider).insertBreathingSession(
            BreathingSessionsCompanion.insert(
              createdAt: DateTime.now(),
              technique: _technique.id,
              durationSeconds: seconds,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nice work — ${seconds}s of calm 🌿')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Breathe')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            SegmentedButton<BreathingTechnique>(
              segments: BreathingTechnique.values
                  .map((t) =>
                      ButtonSegment(value: t, label: Text(t.label)))
                  .toList(),
              selected: {_technique},
              onSelectionChanged: _running
                  ? null
                  : (s) => setState(() => _technique = s.first),
            ),
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(
                        _running ? _controller.value : 0);
                    final scale =
                        _phase.from + (_phase.to - _phase.from) * t;
                    return Container(
                      width: 260 * (_running ? scale : 0.55),
                      height: 260 * (_running ? scale : 0.55),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            scheme.primary.withValues(alpha: 0.35),
                            scheme.primary.withValues(alpha: 0.12),
                          ],
                        ),
                      ),
                      child: Text(
                        _running ? _phase.label : 'Ready',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _running ? _stop : _start,
                  icon: Icon(_running ? Icons.stop : Icons.play_arrow),
                  label: Text(_running ? 'Finish' : 'Start'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
