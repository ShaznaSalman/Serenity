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
