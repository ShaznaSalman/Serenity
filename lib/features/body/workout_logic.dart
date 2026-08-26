import 'dart:math' as math;

import '../../core/database/app_database.dart';

/// Estimated one-rep max (Epley). Null when it can't be estimated.
/// Only meaningful for 1–12 reps; beyond that the estimate drifts.
double? estimateOneRepMax(double? weight, int? reps) {
  if (weight == null || reps == null || weight <= 0 || reps <= 0) return null;
  if (reps == 1) return weight;
  if (reps > 12) return null;
  return weight * (1 + reps / 30);
}

/// Weight × reps for one set (0 if either is missing).
double setVolume(WorkoutSet s) => (s.weight ?? 0) * (s.reps ?? 0);

/// Kinds of personal record a set can hit.
enum PrKind { weight, oneRepMax, volume, reps, time }

extension PrKindLabel on PrKind {
  String get label => switch (this) {
        PrKind.weight => 'Heaviest weight',
        PrKind.oneRepMax => 'Best estimated 1RM',
        PrKind.volume => 'Best set volume',
        PrKind.reps => 'Most reps',
        PrKind.time => 'Longest hold',
      };
}

/// Best values reached so far for one exercise.
class PersonalBests {
  const PersonalBests({
    this.weight,
    this.oneRepMax,
    this.volume,
    this.reps,
    this.seconds,
  });
  final double? weight;
  final double? oneRepMax;
  final double? volume;
  final int? reps;
  final int? seconds;

  static PersonalBests of(Iterable<WorkoutSet> sets) {
    double? w, orm, vol;
    int? reps, secs;
    double? maxD(double? a, double? b) =>
        a == null ? b : (b == null ? a : math.max(a, b));
    int? maxI(int? a, int? b) =>
        a == null ? b : (b == null ? a : math.max(a, b));
    for (final s in sets) {
      if (!s.done || s.setType == 'warmup') continue;
      if ((s.weight ?? 0) > 0) w = maxD(w, s.weight);
      orm = maxD(orm, estimateOneRepMax(s.weight, s.reps));
      final v = setVolume(s);
      if (v > 0) vol = maxD(vol, v);
      if ((s.reps ?? 0) > 0) reps = maxI(reps, s.reps);
      if ((s.seconds ?? 0) > 0) secs = maxI(secs, s.seconds);
    }
    return PersonalBests(
        weight: w, oneRepMax: orm, volume: vol, reps: reps, seconds: secs);
  }
}

/// Which records [set] beats compared to [before] (bests from earlier
/// workouts). A first-ever set doesn't count as a record.
Set<PrKind> recordsBeaten(WorkoutSet set, PersonalBests before, String kind) {
  if (!set.done || set.setType == 'warmup') return const {};
  final out = <PrKind>{};
  bool beats(num? now, num? best) =>
      now != null && now > 0 && best != null && now > best;
  switch (kind) {
    case 'weight_reps':
      if (beats(set.weight, before.weight)) out.add(PrKind.weight);
      if (beats(estimateOneRepMax(set.weight, set.reps), before.oneRepMax)) {
        out.add(PrKind.oneRepMax);
      }
      if (beats(setVolume(set), before.volume)) out.add(PrKind.volume);
    case 'reps':
      if (beats(set.reps, before.reps)) out.add(PrKind.reps);
    case 'time':
      if (beats(set.seconds, before.seconds)) out.add(PrKind.time);
  }
  return out;
}

/// Warm-up ramp toward a [working] weight: empty bar, then 50/70/85 %.
/// Weights are rounded to [step] and never go below [barWeight].
List<({double weight, int reps})> warmupSets(double working,
    {double barWeight = 20, double step = 2.5}) {
  if (working <= barWeight) return const [];
  double round(double w) => math.max(barWeight, (w / step).round() * step);
  final ramp = <({double weight, int reps})>[(weight: barWeight, reps: 10)];
  for (final (pct, reps) in [(0.5, 5), (0.7, 3), (0.85, 1)]) {
    final w = round(working * pct);
    if (w > ramp.last.weight && w < working) {
      ramp.add((weight: w, reps: reps));
    }
  }
  return ramp;
}

/// Plates per side to load [target] on a bar of [bar] kg, greedily from
/// the heaviest of [plates]. [remainder] is what couldn't be matched.
({List<double> perSide, double remainder}) platesFor(
  double target, {
  double bar = 20,
  List<double> plates = const [25, 20, 15, 10, 5, 2.5, 1.25],
}) {
  var perSideLeft = (target - bar) / 2;
  if (perSideLeft <= 0) return (perSide: const [], remainder: 0);
  final sorted = [...plates]..sort((a, b) => b.compareTo(a));
  final out = <double>[];
  for (final p in sorted) {
    while (perSideLeft + 1e-9 >= p) {
      out.add(p);
      perSideLeft -= p;
    }
  }
  return (perSide: out, remainder: perSideLeft * 2);
}

String formatWeight(double? kg) {
  if (kg == null) return '';
  return kg == kg.roundToDouble()
      ? kg.toStringAsFixed(0)
      : kg.toStringAsFixed(kg * 10 == (kg * 10).roundToDouble() ? 1 : 2);
}

String formatSeconds(int s) {
  final m = s ~/ 60, r = s % 60;
  if (m == 0) return '${r}s';
  return r == 0 ? '${m}m' : '${m}m ${r}s';
}

/// One-line summary of a set for history lists ("60 kg × 8", "45s").
String describeSet(WorkoutSet s, String kind) {
  final parts = <String>[];
  switch (kind) {
    case 'weight_reps':
      parts.add('${formatWeight(s.weight ?? 0)} kg × ${s.reps ?? 0}');
    case 'reps':
      parts.add('${s.reps ?? 0} reps');
    case 'time':
      parts.add(formatSeconds(s.seconds ?? 0));
    case 'distance_time':
      if (s.distanceKm != null) parts.add('${formatWeight(s.distanceKm)} km');
      if (s.seconds != null) parts.add(formatSeconds(s.seconds!));
  }
  if (s.setType == 'warmup') parts.add('(warm-up)');
  return parts.join(' · ');
}

/// Total volume (kg) of a workout's done, non-warm-up sets.
double workoutVolume(Iterable<WorkoutSet> sets) => sets
    .where((s) => s.done && s.setType != 'warmup')
    .fold(0.0, (v, s) => v + setVolume(s));
