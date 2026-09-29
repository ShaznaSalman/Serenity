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
