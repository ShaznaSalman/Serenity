import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'faith_providers.dart';
import 'faith_settings.dart';

/// Shown wherever prayer times or qibla need a location that isn't set yet.
class LocationSetupCard extends ConsumerWidget {
  const LocationSetupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.location_on_outlined, size: 40),
              const SizedBox(height: 12),
              Text('Set your location',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Prayer times and the qibla are calculated on your phone from '
                'your approximate location. It is never sent anywhere.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const LocationButtons(),
            ]),
          ),
        ),
      ),
    );
  }
}

class LocationButtons extends ConsumerStatefulWidget {
