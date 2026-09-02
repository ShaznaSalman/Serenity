import 'dart:math' as math;

import 'yoga_library.dart';

/// How long one pose is held, by style.
int holdSeconds(String style) => switch (style) {
      'vinyasa' => 30,
      'hatha' => 45,
      'yin' => 180,
      _ => 240, // restorative
    };

/// Builds a fresh session of about [minutes] for [style], favouring poses
/// that match [focus]. Deterministic for a given [seed].
YogaFlow buildYogaSession({
  required int minutes,
  required String style,
  Set<String> focus = const {},
  bool beginner = true,
  int seed = 0,
}) {
  final rnd = math.Random(seed);
  final budget = minutes * 60;
  final hold = holdSeconds(style);
  final gentle = style == 'yin' || style == 'restorative';
  final maxIntensity = gentle ? 1 : (beginner ? 2 : 3);
  final steps = <FlowStep>[];
  final used = <String>{};
  int total() => steps.fold(0, (s, x) => s + x.seconds);

  void add(YogaPose p, int seconds) {
    used.add(p.key);
    if (p.sided) {
      steps.addAll(bothSides(p.key, seconds));
    } else {
      steps.add(FlowStep(p.key, seconds));
    }
  }

  int cost(YogaPose p, int seconds) => p.sided ? seconds * 2 : seconds;

  double score(YogaPose p) =>
      p.focus.intersection(focus).length * 2 + rnd.nextDouble();

  List<YogaPose> ranked(bool Function(YogaPose) where) {
    final list = yogaPoses
        .where((p) => !used.contains(p.key) && p.intensity <= maxIntensity && where(p))
        .map((p) => (p, score(p)))
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final e in list) e.$1];
  }

  // Savasana time is reserved up front and gets any leftover at the end.
  final savasana = math.max(gentle ? 180 : 120, (budget * (gentle ? 0.15 : 0.1)).round());

  // 1. Centering.
  add(yogaPoseByKey['easy_seat']!, gentle ? 120 : 60);
  if (gentle && minutes >= 30) {
    add(yogaPoseByKey['box_breathing']!, 120);
  }

  if (!gentle) {
    // 2. Warm-up.
    add(yogaPoseByKey['cat_cow']!, 60);
    add(yogaPoseByKey['downward_dog']!, hold);
    final extraWarm = ranked((p) => p.role == PoseRole.warmup).firstOrNull;
    if (extraWarm != null) add(extraWarm, hold);

    // 3. Main: standing then floor work, leaving room for cool-down.
    const cooldownReserve = 3 * 60;
    final link = [
      const FlowStep('plank', 10),
      if (!beginner) const FlowStep('low_plank', 5),
      const FlowStep('cobra', 10),
      const FlowStep('downward_dog', 15),
    ];
    final linkCost = link.fold(0, (s, x) => s + x.seconds);
    for (final role in [PoseRole.standing, PoseRole.floor]) {
      for (final p in ranked((p) => p.role == role)) {
        final c = cost(p, hold) +
            (style == 'vinyasa' && role == PoseRole.standing ? linkCost : 0);
        if (total() + c + cooldownReserve + savasana > budget) continue;
        add(p, hold);
        if (style == 'vinyasa' && role == PoseRole.standing) {
          steps.addAll(link);
        }
        // Keep standing work to about half the session.
        if (role == PoseRole.standing && total() > budget * 0.55) break;
      }
    }

    // 4. Cool-down.
    for (final p in ranked((p) => p.role == PoseRole.cooldown && p.key != 'legs_up_wall')) {
      if (total() + cost(p, hold) + savasana > budget) continue;
      add(p, hold);
    }
  } else {
    // Yin / restorative: long, passive floor holds.
    for (final p in ranked((p) =>
        p.yin && (p.role == PoseRole.floor || p.role == PoseRole.cooldown))) {
      if (total() + cost(p, hold) + savasana > budget) {
        // Try a shorter hold before giving up on this pose.
        final shorter = (hold * 0.6).round();
        if (total() + cost(p, shorter) + savasana <= budget) add(p, shorter);
        continue;
      }
      add(p, hold);
    }
  }

  // 5. Rest, absorbing whatever time is left.
  final left = budget - total();
  steps.add(FlowStep('corpse', math.max(savasana, left)));

  final focusName = focus.isEmpty
      ? ''
      : ' · ${focus.map((f) => yogaFocusLabels[f] ?? f).join(', ')}';
  return YogaFlow(
    'built',
    '$minutes-min ${yogaStyleLabels[style] ?? style}$focusName',
    'Built for you just now.',
    steps,
    style: style,
  );
}
