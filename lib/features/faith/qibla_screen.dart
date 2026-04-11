import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'faith_settings.dart';
import 'location_setup.dart';

class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(faithSettingsProvider);
    final coords = s.coordinates;
    return Scaffold(
      appBar: AppBar(title: const Text('Qibla')),
      body: coords == null
          ? const LocationSetupCard()
          : _Compass(
              qibla: Qibla.qibla(coords),
              distanceKm: Geolocator.distanceBetween(
                    coords.latitude,
                    coords.longitude,
                    Qibla.makkah.latitude,
                    Qibla.makkah.longitude,
                  ) /
                  1000,
            ),
    );
  }
}

class _Compass extends StatelessWidget {
  const _Compass({required this.qibla, required this.distanceKm});

  /// Bearing to the Kaaba, degrees clockwise from true north.
  final double qibla;
  final double distanceKm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The compass plugin has no browser support; show the bearing instead.
    if (kIsWeb) return _NoSensor(qibla: qibla, distanceKm: distanceKm);
    final events = FlutterCompass.events;
    return StreamBuilder<CompassEvent>(
      stream: events,
      builder: (context, snap) {
        final heading = snap.data?.heading;
        if (events == null || (snap.hasData && heading == null)) {
          return _NoSensor(qibla: qibla, distanceKm: distanceKm);
        }
        if (heading == null) {
          return const Center(child: CircularProgressIndicator());
        }
        // Angle of the qibla relative to where the top of the phone points.
        final rel = ((qibla - heading) % 360 + 360) % 360;
        final aligned = rel < 4 || rel > 356;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                aligned ? 'Facing the Qibla' : 'Turn until the arrow points up',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: aligned ? scheme.primary : null,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 32),
              AspectRatio(
                aspectRatio: 1,
                child: Stack(alignment: Alignment.center, children: [
                  // Dial rotates so N stays pointing north.
                  Transform.rotate(
                    angle: -heading * math.pi / 180,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _DialPainter(scheme),
                    ),
                  ),
                  Transform.rotate(
                    angle: rel * math.pi / 180,
                    child: Icon(Icons.navigation,
                        size: 120,
                        color: aligned ? scheme.primary : scheme.tertiary),
                  ),
                ]),
              ),
              const SizedBox(height: 32),
              Text('Qibla ${qibla.toStringAsFixed(1)}° from north · '
                  '${distanceKm.round()} km to Makkah'),
              const SizedBox(height: 8),
              Text(
                'Keep the phone flat and away from metal and magnets. '
                'If it seems off, move the phone in a figure-8 to calibrate.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NoSensor extends StatelessWidget {
  const _NoSensor({required this.qibla, required this.distanceKm});
  final double qibla;
  final double distanceKm;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          '${kIsWeb ? 'The live compass works in the phone app.' : 'This phone has no compass sensor.'}\n\n'
          'The Qibla is ${qibla.toStringAsFixed(1)}° clockwise from north '
          '(${distanceKm.round()} km to Makkah).',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.scheme);
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas.drawCircle(c, r, Paint()..color = scheme.surfaceContainerHigh);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = scheme.outlineVariant);
    final tick = Paint()
      ..color = scheme.outline
      ..strokeWidth = 2;
    for (var d = 0; d < 360; d += 15) {
      final a = d * math.pi / 180;
      final len = d % 90 == 0 ? 16.0 : 8.0;
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(c + dir * r, c + dir * (r - len), tick);
    }
    const labels = {'N': 0, 'E': 90, 'S': 180, 'W': 270};
    labels.forEach((label, d) {
      final a = d * math.pi / 180;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: label == 'N' ? scheme.error : scheme.onSurfaceVariant,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = c + Offset(math.sin(a), -math.cos(a)) * (r - 34);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    });
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.scheme != scheme;
}
