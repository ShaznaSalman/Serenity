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
