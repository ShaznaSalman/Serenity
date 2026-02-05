import 'package:flutter/material.dart';

/// Visual metadata for the 1..5 mood scale.
class MoodLevel {
  const MoodLevel(this.score, this.emoji, this.label, this.color);
  final int score;
  final String emoji;
  final String label;
  final Color color;
}

const List<MoodLevel> moodLevels = [
  MoodLevel(1, '😣', 'Awful', Color(0xFFE57373)),
  MoodLevel(2, '🙁', 'Low', Color(0xFFFFB74D)),
  MoodLevel(3, '😐', 'Okay', Color(0xFFFFD54F)),
  MoodLevel(4, '🙂', 'Good', Color(0xFF81C784)),
  MoodLevel(5, '😄', 'Great', Color(0xFF4DB6AC)),
];

MoodLevel moodFor(int score) =>
    moodLevels.firstWhere((m) => m.score == score, orElse: () => moodLevels[2]);
