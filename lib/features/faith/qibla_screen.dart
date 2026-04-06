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

