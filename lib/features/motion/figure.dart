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

double _l(double a, double b, double v) => a + (b - a) * v;
P _lp(P a, P b, double v) => (_l(a.$1, b.$1, v), _l(a.$2, b.$2, v));
P _polar(P o, double deg, double r) =>
    (o.$1 + r * math.cos(deg * math.pi / 180), o.$2 + r * math.sin(deg * math.pi / 180));
P _mirror(P p) => (-p.$1, p.$2);

/// All joints of the figure at one instant.
class Joints {
  late P hip, neck, head;
  late double headDeg, curve;
  // Index 0 is the near/right limb, 1 the far/left one.
  final shoulder = <P>[], elbow = <P>[], hand = <P>[];
  final hipJ = <P>[], knee = <P>[], ankle = <P>[], toe = <P>[];

  Iterable<P> get all => [
        hip, neck, (head.$1, head.$2 + _headR), (head.$1 + _headR, head.$2),
        (head.$1 - _headR, head.$2),
        ...elbow, ...hand, ...knee, ...ankle, ...toe,
      ];
}

/// Two-bone solve from [a] toward [target]; returns (middle joint, end).
/// [pick] chooses between the two possible bends.
(P, P) _solve(P a, P target, double l1, double l2, double Function(P) pick) {
  var dx = target.$1 - a.$1, dy = target.$2 - a.$2;
  var d = math.sqrt(dx * dx + dy * dy);
  if (d < 1e-6) {
    dx = 0;
    dy = -1;
    d = 1e-6;
  } else {
    dx /= d;
    dy /= d;
  }
  final r = d.clamp((l1 - l2).abs() + 0.01, l1 + l2 - 0.0005);
  final end = (a.$1 + dx * r, a.$2 + dy * r);
  final along = (l1 * l1 - l2 * l2 + r * r) / (2 * r);
  var off = math.sqrt(math.max(0, l1 * l1 - along * along));
  // Nearly straight limbs read better fully straight.
  final reach = r / (l1 + l2);
  if (reach > 0.96) off *= (1 - reach) / 0.04;
  final mx = a.$1 + dx * along, my = a.$2 + dy * along;
  final p1 = (mx - dy * off, my + dx * off); // counter-clockwise side
  final p2 = (mx + dy * off, my - dx * off);
  return (pick(p1) >= pick(p2) ? p1 : p2, end);
}

Joints solveMove(Move m, double phase) {
  final n = m.frames.length;
  final pos = (phase % 1) * n;
  final i = pos.floor() % n;
  final a = m.frames[i], b = m.frames[(i + 1) % n];
  // Ease, with a short hold at each key pose.
  final raw = ((pos - pos.floor()) * 1.25 - 0.125).clamp(0.0, 1.0);
  final v = Curves.easeInOut.transform(raw);
  final breath = n == 1 ? math.sin(phase * 2 * math.pi) : 0.0;

  P side2(P? own, P main) => own ?? (m.front ? _mirror(main) : main);
  final j = Joints();
  final t = _l(a.t, b.t, v) + breath * 0.9;
  j.hip = (_l(a.x, b.x, v), _l(a.y, b.y, v) + breath * 0.004);
  j.neck = _polar(j.hip, t, _torso + breath * 0.008);
  j.headDeg = t + _l(a.hd, b.hd, v);
  j.head = _polar(j.neck, j.headDeg, 0.20);
  j.curve = _l(a.c, b.c, v);
  final lift = _l(a.sh, b.sh, v);

  final hands = [_lp(a.h, b.h, v), _lp(side2(a.h2, a.h), side2(b.h2, b.h), v)];
  final feet = [_lp(a.f, b.f, v), _lp(side2(a.f2, a.f), side2(b.f2, b.f), v)];
  P? kneeAt(P? ka, P? kb) => ka != null && kb != null ? _lp(ka, kb, v) : null;
  P? mir(P? p) => p == null || !m.front ? p : _mirror(p);
  final knees = [kneeAt(a.k, b.k), kneeAt(a.k2 ?? mir(a.k), b.k2 ?? mir(b.k))];

  for (var s = 0; s < 2; s++) {
    final sign = s == 0 ? 1.0 : -1.0;
    final sh = m.front
        ? (_polar(j.neck, t - 90, sign * _shoulderW).$1,
            _polar(j.neck, t - 90, sign * _shoulderW).$2 - 0.03 + lift)
        : (j.neck.$1, j.neck.$2 + lift);
    final hp = m.front ? (j.hip.$1 + sign * _hipW, j.hip.$2) : j.hip;
    j.shoulder.add(sh);
    j.hipJ.add(hp);

    // Side view: elbows bend one way and knees the other, whatever the
    // body's orientation. Front view: both bend outward.
    double ccw(P o, P target, P p) =>
        (target.$1 - o.$1) * (p.$2 - o.$2) - (target.$2 - o.$2) * (p.$1 - o.$1);
    final (el, ha) = _solve(sh, hands[s], _upper, _fore,
        (p) => m.front ? p.$1 * sign - p.$2 * 0.05 : -ccw(sh, hands[s], p));
    P aboveFloor(P p) => m.top || p.$2 >= 0.05 ? p : (p.$1, 0.05);
    j.elbow.add(aboveFloor(el));
    j.hand.add(ha);

    final fixed = knees[s];
    if (fixed != null) {
      j.knee.add(fixed);
      j.ankle.add(feet[s]);
    } else {
      final (kn, an) = _solve(hp, feet[s], m.thigh, _shin,
          (p) => m.front ? p.$1 * sign : ccw(hp, feet[s], p));
      j.knee.add(aboveFloor(kn));
      j.ankle.add(an);
    }

    // Feet: flat or on the toes near the floor, otherwise follow the shin.
    final k = j.knee[s], an = j.ankle[s];
    final dx = an.$1 - k.$1, dy = an.$2 - k.$2;
    final len = math.max(1e-6, math.sqrt(dx * dx + dy * dy));
    if (m.front) {
      j.toe.add((an.$1 + sign * 0.05, an.$2 - (m.top ? 0.05 : 0.02)));
    } else if (an.$2 < 0.24 && k.$2 > an.$2 + 0.09) {
      final drop = math.max(0.0, an.$2 - 0.045);
      j.toe.add((
        an.$1 + math.sqrt(math.max(0.002, _foot * _foot - drop * drop)),
        an.$2 - drop
      ));
    } else if (dx < -0.3 * len && an.$2 < 0.12) {
      j.toe.add((an.$1 - _foot * 0.8, an.$2 - 0.01)); // top of foot on floor
    } else {
      j.toe.add((an.$1 - dy / len * _foot, an.$2 + dx / len * _foot));
    }
  }
  return j;
}

class FigurePainter extends CustomPainter {
  FigurePainter({
    required this.move,
    required this.phase,
    required this.scheme,
    this.highlight = const {},
    this.mirror = false,
  });
  final Move move;
  final double phase;
  final ColorScheme scheme;
  final Set<Part> highlight;
  final bool mirror;

  Rect _bounds() {
    var l = -0.35, r = 0.35, b = -0.06, t = 0.9;
    void add(double x, double y) {
      l = math.min(l, x);
      r = math.max(r, x);
      b = math.min(b, y);
      t = math.max(t, y);
    }

    if (move.hold == Hold.rope) {
      add(-0.6, 0);
      add(0.6, 2.05);
    }
    final n = move.frames.length;
    for (var i = 0; i < n * 2; i++) {
      for (final p in solveMove(move, i / (n * 2)).all) {
        add(p.$1, p.$2);
      }
    }
    for (final p in move.props) {
      switch (p.kind) {
        case PropKind.box:
          add(p.a, p.b);
          add(p.a + p.c, p.b + p.d);
        case PropKind.line:
          add(p.a, p.b);
          add(p.c, p.d);
        case PropKind.circle:
          add(p.a - p.c, p.b - p.c);
          add(p.a + p.c, p.b + p.c);
        case PropKind.cable:
          add(p.a, p.b);
      }
    }
    final pad = move.hold == Hold.barbell ? 0.18 : 0.1;
    return Rect.fromLTRB(l - pad, b, r + pad, t + pad);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = _bounds();
    final scale = math.min(size.width / box.width, size.height / box.height);
    final cx = box.center.dx;
    final ox = size.width / 2;
    final oy = size.height / 2 + box.center.dy * scale;
    Offset o(P p) =>
        Offset(ox + (p.$1 - cx) * scale * (mirror ? -1 : 1), oy - p.$2 * scale);

    final j = solveMove(move, phase);
    final near = scheme.primary;
    final far = Color.lerp(scheme.primary, scheme.surface, 0.45)!;
    final hot = scheme.brightness == Brightness.dark
        ? const Color(0xFFFFB868)
        : const Color(0xFFE07A1F);
    final hotFar = Color.lerp(hot, scheme.surface, 0.35)!;
    final gear = scheme.outline;

    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..strokeWidth = w * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    void seg(P a, P b, Color c, double w) =>
        canvas.drawLine(o(a), o(b), stroke(c, w));

    // ------------------------------------------------ floor and equipment
    if (move.top) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromPoints(o((-0.34, -0.02)), o((0.34, box.bottom - 0.04))),
            Radius.circular(0.06 * scale)),
        Paint()..color = scheme.surfaceContainerHighest,
      );
    } else {
      seg((box.left, -0.01), (box.right, -0.01), scheme.outlineVariant, 0.015);
    }
    for (final p in move.props) {
      switch (p.kind) {
        case PropKind.line:
          seg((p.a, p.b), (p.c, p.d), gear, 0.035);
        case PropKind.box:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromPoints(o((p.a, p.b)), o((p.a + p.c, p.b + p.d))),
                Radius.circular(0.03 * scale)),
            Paint()..color = scheme.outlineVariant,
          );
        case PropKind.circle:
          canvas.drawCircle(o((p.a, p.b)), p.c * scale, stroke(gear, 0.03));
        case PropKind.cable:
          seg((p.a, p.b), j.hand[0], gear, 0.014);
          if (move.front) seg((-p.a, p.b), j.hand[1], gear, 0.014);
      }
    }

    void leg(int s) {
      final c = s == 0 || move.front ? near : far;
      final h = s == 0 || move.front ? hot : hotFar;
      seg(j.knee[s], j.ankle[s], highlight.contains(Part.shin) ? h : c, 0.085);
      seg(j.ankle[s], j.toe[s], c, 0.065);
      seg(j.hipJ[s], j.knee[s], highlight.contains(Part.thigh) ? h : c, 0.115);
    }

    void arm(int s) {
      final c = s == 0 || move.front ? near : far;
      final h = s == 0 || move.front ? hot : hotFar;
      if (s == 0 || move.front) {
        // A thin dark edge keeps the arm visible in front of the body.
        final edge = Color.lerp(near, scheme.surface, 0.7)!;
        seg(j.shoulder[s], j.elbow[s], edge, 0.105);
        seg(j.elbow[s], j.hand[s], edge, 0.09);
      }
      seg(j.elbow[s], j.hand[s], highlight.contains(Part.forearm) ? h : c, 0.062);
      seg(j.shoulder[s], j.elbow[s],
          highlight.contains(Part.upperArm) ? h : c, 0.078);
      canvas.drawCircle(o(j.hand[s]), 0.04 * scale, Paint()..color = c);
    }

    void torso() {
      final c = highlight.contains(Part.torso) ? hot : near;
      // Curve bulges toward the back for +, the front for −.
      final dx = j.neck.$1 - j.hip.$1, dy = j.neck.$2 - j.hip.$2;
      final mid = (
        (j.hip.$1 + j.neck.$1) / 2 - dy / _torso * j.curve * 2,
        (j.hip.$2 + j.neck.$2) / 2 + dx / _torso * j.curve * 2
      );
      final a = o(j.hip), b = o(j.neck), m = o(mid);
      if (move.front) {
        final path = Path()
          ..moveTo(o(j.hipJ[0]).dx, o(j.hipJ[0]).dy)
          ..lineTo(o(j.shoulder[0]).dx, o(j.shoulder[0]).dy)
          ..lineTo(o(j.shoulder[1]).dx, o(j.shoulder[1]).dy)
          ..lineTo(o(j.hipJ[1]).dx, o(j.hipJ[1]).dy)
          ..close();
        canvas.drawPath(path, Paint()..color = c);
        canvas.drawPath(path, stroke(c, 0.1));
      } else {
        canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy),
            stroke(c, 0.17));
      }
    }

    void head() {
      seg(j.neck, j.head, near, 0.07);
      canvas.drawCircle(o(j.head), _headR * scale, Paint()..color = near);
      if (!move.front) {
        // A small nose shows which way the figure faces.
        final nose = _polar(j.head, j.headDeg - 90, _headR);
        canvas.drawCircle(o(nose), 0.024 * scale, Paint()..color = near);
      }
    }

    if (move.front) {
      leg(1);
      leg(0);
      torso();
      head();
      arm(1);
      arm(0);
    } else {
      arm(1);
      leg(1);
      torso();
      head();
      leg(0);
      arm(0);
    }
    _drawHold(canvas, o, scale, j, seg, gear);
  }

  void _drawHold(Canvas canvas, Offset Function(P) o, double scale, Joints j,
      void Function(P, P, Color, double) seg, Color gear) {
    final fill = Paint()..color = gear;
    final steel = scheme.onSurfaceVariant;
    switch (move.hold) {
      case Hold.none:
        break;
      case Hold.dumbbell:
        for (final h in move.front ? j.hand : [j.hand[0]]) {
          seg((h.$1 - 0.07, h.$2), (h.$1 + 0.07, h.$2), steel, 0.03);
          for (final s in [-1, 1]) {
            seg((h.$1 + s * 0.08, h.$2 - 0.035), (h.$1 + s * 0.08, h.$2 + 0.035),
                steel, 0.045);
          }
        }
      case Hold.barbell:
        if (move.front) {
          final y = (j.hand[0].$2 + j.hand[1].$2) / 2;
          final x = (j.hand[0].$1 + j.hand[1].$1) / 2;
          seg((x - 0.75, y), (x + 0.75, y), steel, 0.025);
          for (final s in [-1, 1]) {
            seg((x + s * 0.68, y - 0.14), (x + s * 0.68, y + 0.14), steel, 0.05);
          }
        } else {
          final c = o(j.hand[0]);
          canvas.drawCircle(c, 0.16 * scale,
              Paint()..color = steel.withValues(alpha: 0.45));
          canvas.drawCircle(c, 0.035 * scale, Paint()..color = steel);
        }
      case Hold.backBar:
        final c = o(_polar(j.neck, j.headDeg + 90, 0.07));
        canvas.drawCircle(c, 0.16 * scale,
            Paint()..color = steel.withValues(alpha: 0.45));
        canvas.drawCircle(c, 0.035 * scale, Paint()..color = steel);
      case Hold.kettlebell:
        final h = j.hand[0];
        canvas.drawCircle(
            o((h.$1, h.$2 - 0.09)), 0.085 * scale, Paint()..color = steel);
      case Hold.band:
        seg(j.hand[0], j.hand[1], steel, 0.02);
      case Hold.block:
        final a = j.knee[0], b = j.knee[1];
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: o(((a.$1 + b.$1) / 2, (a.$2 + b.$2) / 2)),
                    width: 0.16 * scale,
                    height: 0.12 * scale),
                Radius.circular(0.02 * scale)),
            fill);
      case Hold.rope:
        // One full turn per hop, drawn as a loop through both hands.
        final turn = math.cos(phase * 2 * math.pi * 2);
        final a = o(j.hand[0]), b = o(j.hand[1]);
        final ctrlY = 1.0 + turn * 1.3;
        canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..cubicTo(o((0.75, ctrlY)).dx, o((0.75, ctrlY)).dy,
                  o((-0.75, ctrlY)).dx, o((-0.75, ctrlY)).dy, b.dx, b.dy),
            Paint()
              ..color = steel
              ..strokeWidth = 0.018 * scale
              ..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(FigurePainter old) =>
      old.phase != phase ||
      old.move != move ||
      old.scheme != scheme ||
      old.mirror != mirror;
}
