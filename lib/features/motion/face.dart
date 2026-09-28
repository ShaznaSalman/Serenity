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
  'jaw_release': [Face(jaw: -1), Face(jaw: 1)],
  'nose_shortener': [Face(), Face(nose: 1)],
};

class FacePainter extends CustomPainter {
  FacePainter(this.frames, this.phase, this.scheme);
  final List<Face> frames;
  final double phase;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final pos = (phase % 1) * frames.length;
    final i = pos.floor() % frames.length;
    final raw = ((pos - pos.floor()) * 1.8 - 0.4).clamp(0.0, 1.0);
    final f = Face.lerp(frames[i], frames[(i + 1) % frames.length],
        Curves.easeInOut.transform(raw));

    final s = size.shortestSide / 2.5;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s);
    final skin = Paint()..color = scheme.primary;
    final ink = Paint()
      ..color = scheme.onPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = .05
      ..strokeCap = StrokeCap.round;
    final inkFill = Paint()..color = scheme.onPrimary;
    final hot = Paint()
      ..color = (scheme.brightness == Brightness.dark
              ? const Color(0xFFFFB868)
              : const Color(0xFFE07A1F))
          .withValues(alpha: .75);

    // Head, with cheeks and jaw that move.
    final jx = f.jaw * .14;
    final cl = .78 + f.puffL * .16 - f.suck * .2;
    final cr = .78 + f.puffR * .16 - f.suck * .2;
    canvas.drawPath(
      Path()
        ..moveTo(0, -1)
        ..cubicTo(.6, -1, .86, -.55, .8, -.05)
        ..quadraticBezierTo(cr + .06, .35, .42 + jx, .72)
        ..quadraticBezierTo(jx, 1.08, -.42 + jx, .72)
        ..quadraticBezierTo(-cl - .06, .35, -.8, -.05)
        ..cubicTo(-.86, -.55, -.6, -1, 0, -1)
        ..close(),
      skin,
    );
    if (f.puffL > 0) canvas.drawCircle(const Offset(-.56, .33), .24 * f.puffL, hot);
    if (f.puffR > 0) canvas.drawCircle(const Offset(.56, .33), .24 * f.puffR, hot);

    // Features slide up when looking up.
    final dy = -f.up * .22;
    for (final x in [-.32, .32]) {
      canvas.drawCircle(Offset(x, -.15 + dy), .07, inkFill);
      canvas.drawLine(Offset(x - .13 + x * f.brow * .25, -.38 + dy - f.brow * .05),
          Offset(x + .13 + x * f.brow * .25, -.38 + dy - f.brow * .05), ink);
    }
    final nw = .08 + f.nose * .05;
    canvas.drawPath(
        Path()
          ..moveTo(-nw, .14 + dy - f.nose * .05)
          ..quadraticBezierTo(0, .22 + dy - f.nose * .05, nw, .14 + dy - f.nose * .05),
        ink);
    if (f.nose > 0) {
      canvas.drawCircle(Offset(0, .25 + dy), .09 * f.nose, hot);
    }
    if (f.brow > 0) {
      for (final x in [-1, 1]) {
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(x * (.15 + .22 * f.brow), -.66 + dy),
                width: .22,
                height: .16),
            hot);
      }
    }

    // Mouth.
    final mouth = Offset(jx, .5 + dy);
    if (f.tongue > .05) {
      canvas.drawOval(Rect.fromCenter(center: mouth, width: .34, height: .2), inkFill);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(mouth.dx - .1, mouth.dy, .2, .1 + .28 * f.tongue),
              const Radius.circular(.1)),
          hot);
    } else if (f.pucker > .3) {
      canvas.drawCircle(mouth, .05 + .07 * f.pucker, hot);
      canvas.drawCircle(mouth, .05 + .07 * f.pucker, ink);
    } else {
      canvas.drawPath(
          Path()
            ..moveTo(mouth.dx - .2, mouth.dy)
            ..quadraticBezierTo(mouth.dx, mouth.dy + .1, mouth.dx + .2, mouth.dy),
          ink);
    }
  }

  @override
  bool shouldRepaint(FacePainter old) =>
      old.phase != phase || old.scheme != scheme || old.frames != frames;
}
