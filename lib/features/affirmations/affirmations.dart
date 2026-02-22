import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A small built-in library of affirmations. Later these can move into the
/// database so users can add/favorite their own.
const List<String> kAffirmations = [
  'I am doing my best, and that is enough.',
  'I give myself permission to rest.',
  'My feelings are valid, and they will pass.',
  'I am worthy of care and kindness — including my own.',
  'One small step today is still progress.',
  'I can handle whatever this day brings.',
  'I am allowed to let go of what I cannot control.',
  'I choose calm over worry, one breath at a time.',
  'I am growing, even on the hard days.',
  'I deserve moments of peace and joy.',
  'I am grateful for this body that carries me.',
  'I release today and welcome tomorrow gently.',
];

/// Deterministic "affirmation of the day" so it stays stable across rebuilds
/// but changes each day.
final dailyAffirmationProvider = Provider<String>((ref) {
  final now = DateTime.now();
  final dayIndex = DateTime(now.year, now.month, now.day)
          .difference(DateTime(2024))
          .inDays %
      kAffirmations.length;
  return kAffirmations[dayIndex.abs()];
});
