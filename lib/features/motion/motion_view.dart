import 'package:flutter/material.dart';

import 'face.dart';
import 'figure.dart';
import 'moves.dart';

/// Whether there is an animation for this exercise or yoga pose key.
bool hasMotion(String? key) =>
    key != null && (moves.containsKey(key) || faceMoves.containsKey(key));

/// Animated demonstration of an exercise or pose.
///
/// Set [animate] to false in lists, where many are on screen at once. Shows
/// nothing when [motionKey] is unknown (e.g. the user's own exercises).
class MotionView extends StatefulWidget {
  const MotionView(
    this.motionKey, {
    super.key,
    this.muscle,
    this.size,
    this.animate = true,
    this.mirror = false,
  });
  final String? motionKey;

  /// Library muscle to highlight.
  final String? muscle;
  final double? size;
  final bool animate;

  /// Flip for the left side.
  final bool mirror;

  @override
  State<MotionView> createState() => _MotionViewState();
}

class _MotionViewState extends State<MotionView>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);

  void _sync() {
    final key = widget.motionKey;
    final secs = moves[key]?.secs ?? 4.0;
    _c.duration = Duration(
        milliseconds: ((moves[key]?.frames.length == 1 ? secs * 1.6 : secs) * 1000)
            .round());
    // Honour the system "reduce motion" setting.
    final still = !widget.animate || MediaQuery.disableAnimationsOf(context);
    if (still || !hasMotion(key)) {
      _c.stop();
      // Show the working position, not the start.
      final n = moves[key]?.frames.length ?? faceMoves[key]?.length ?? 1;
      _c.value = n > 1 ? 1 / n : 0;
    } else {
      _c.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MotionView old) {
    super.didUpdateWidget(old);
    if (old.motionKey != widget.motionKey || old.animate != widget.animate) {
      _sync();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final key = widget.motionKey;
    if (!hasMotion(key)) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final move = moves[key];
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              size: Size.infinite,
              painter: move != null
                  ? FigurePainter(
                      move: move,
                      phase: _c.value,
                      scheme: scheme,
                      mirror: widget.mirror,
                      highlight: widget.muscle == null
                          ? const {}
                          : partsForMuscle(widget.muscle!),
                    )
                  : FacePainter(faceMoves[key]!, _c.value, scheme),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small still picture for list rows.
class MotionThumb extends StatelessWidget {
  const MotionThumb(this.motionKey, {super.key, this.muscle, this.size = 52});
  final String? motionKey;
  final String? muscle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: hasMotion(motionKey)
          ? MotionView(motionKey, muscle: muscle, animate: false)
          : const Icon(Icons.fitness_center, size: 22),
    );
  }
}
