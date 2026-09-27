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
    return Face(
      puffL: m(a.puffL, b.puffL),
      puffR: m(a.puffR, b.puffR),
      suck: m(a.suck, b.suck),
      tongue: m(a.tongue, b.tongue),
      pucker: m(a.pucker, b.pucker),
      up: m(a.up, b.up),
      brow: m(a.brow, b.brow),
      jaw: m(a.jaw, b.jaw),
      nose: m(a.nose, b.nose),
    );
  }
}

const faceMoves = <String, List<Face>>{
  'cheek_puff': [Face(puffL: 1), Face(puffR: 1)],
  'fish_face': [Face(), Face(suck: 1, pucker: .7)],
  'tongue_stretch': [Face(), Face(tongue: 1, up: .6)],
  'kiss_the_sky': [Face(), Face(pucker: 1, up: 1)],
  'forehead_smoother': [Face(), Face(brow: 1)],
