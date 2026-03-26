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
