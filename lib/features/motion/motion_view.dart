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
