import 'package:flutter/material.dart';

/// Expression for the face-yoga animations; every value runs 0–1
/// (jaw: −1 left … 1 right).
class Face {
  const Face({
    this.puffL = 0,
    this.puffR = 0,
    this.suck = 0,
    this.tongue = 0,
    this.pucker = 0,
    this.up = 0,
    this.brow = 0,
    this.jaw = 0,
    this.nose = 0,
  });
  final double puffL, puffR, suck, tongue, pucker, up, brow, jaw, nose;

  static Face lerp(Face a, Face b, double v) {
    double m(double x, double y) => x + (y - x) * v;
