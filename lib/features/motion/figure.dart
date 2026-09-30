import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A point in figure space: x to the right, y up, floor at y = 0.
/// The figure is about 1.7 units tall.
typedef P = (double, double);

/// One key pose. Only hips, torso angle, hands and feet are given; knees and
/// elbows are solved so limbs always keep their length.
///
/// Side view: the figure faces right. Torso angle [t] is in degrees from hip
/// to shoulder: 90 upright, 0 face-down, 180 on the back.
/// Front view: [h]/[f]/[k] are the right side; the left mirrors them unless
/// [h2]/[f2]/[k2] are given.
class Fig {
  const Fig(this.x, this.y, this.t,
      {required this.h,
      this.h2,
      required this.f,
      this.f2,
      this.k,
      this.k2,
      this.hd = 0,
      this.c = 0,
      this.sh = 0});
  final double x, y, t;
  final P h, f;
  final P? h2, f2;

  /// Explicit knee positions, for folded legs seen from the front.
  final P? k, k2;

  /// Head tilt (degrees), spine curve (+ rounded, − arched), shoulder lift.
  final double hd, c, sh;
}

enum Hold { none, dumbbell, barbell, backBar, kettlebell, band, rope, block }

enum PropKind { line, box, circle, cable }

class Prop {
  const Prop.line(this.a, this.b, this.c, this.d) : kind = PropKind.line;

  /// Filled box: left, bottom, width, height.
  const Prop.box(this.a, this.b, this.c, this.d) : kind = PropKind.box;
  const Prop.circle(this.a, this.b, this.c)
      : d = 0,
        kind = PropKind.circle;

  /// A cable or band from a fixed point to the hands.
  const Prop.cable(this.a, this.b)
      : c = 0,
        d = 0,
        kind = PropKind.cable;
  final PropKind kind;
  final double a, b, c, d;
}

/// A looping movement. One frame means a held pose that gently breathes.
class Move {
  const Move(this.frames,
      {this.front = false,
      this.top = false,
      this.secs = 2.6,
      this.hold = Hold.none,
      this.props = const [],
      this.thigh = 0.44});
  final List<Fig> frames;
  final bool front;

  /// Seen from above (lying down): no floor line, a mat behind.
  final bool top;
  final double secs;
  final Hold hold;
  final List<Prop> props;

  /// Shorter when a seated thigh points at the viewer.
  final double thigh;
}

/// Body parts that can be highlighted.
enum Part { torso, upperArm, forearm, thigh, shin }

Set<Part> partsForMuscle(String muscle) => switch (muscle) {
      'chest' || 'upper_back' || 'lats' || 'lower_back' || 'traps' || 'abs' ||
      'obliques' =>
        {Part.torso},
      'shoulders' || 'rear_delts' || 'biceps' || 'triceps' => {Part.upperArm},
      'forearms' => {Part.forearm},
      'glutes' || 'quads' || 'hamstrings' || 'adductors' || 'abductors' => {
          Part.thigh
        },
      'calves' => {Part.shin},
      _ => const {},
    };

const _torso = 0.50, _shin = 0.42, _upper = 0.28, _fore = 0.26;
const _headR = 0.105, _foot = 0.15, _shoulderW = 0.17, _hipW = 0.10;

