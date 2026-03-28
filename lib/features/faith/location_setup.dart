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
  const LocationButtons({super.key});

  @override
  ConsumerState<LocationButtons> createState() => _LocationButtonsState();
}

class _LocationButtonsState extends ConsumerState<LocationButtons> {
  bool _busy = false;

  Future<void> _useGps() async {
    setState(() => _busy = true);
    try {
      final pos = await getApproximatePosition();
      await ref
          .read(faithSettingsProvider.notifier)
          .setLocation(pos.latitude, pos.longitude, place: 'Current location');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _manual() async {
    final s = ref.read(faithSettingsProvider);
    final lat = TextEditingController(text: s.latitude?.toString() ?? '');
    final lng = TextEditingController(text: s.longitude?.toString() ?? '');
    final place = TextEditingController(text: s.placeName ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter location'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: place,
            decoration: const InputDecoration(labelText: 'Place name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: lat,
            keyboardType: const TextInputType.numberWithOptions(
                decimal: true, signed: true),
            decoration:
                const InputDecoration(labelText: 'Latitude (e.g. 6.9271)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: lng,
            keyboardType: const TextInputType.numberWithOptions(
                decimal: true, signed: true),
            decoration:
                const InputDecoration(labelText: 'Longitude (e.g. 79.8612)'),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    final la = double.tryParse(lat.text.trim());
    final lo = double.tryParse(lng.text.trim());
    if (la == null || lo == null || la.abs() > 90 || lo.abs() > 180) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Those coordinates are not valid.')));
      }
      return;
    }
    await ref.read(faithSettingsProvider.notifier).setLocation(la, lo,
        place: place.text.trim().isEmpty ? null : place.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: _busy ? null : _useGps,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.my_location),
          label: const Text('Use my location'),
        ),
        OutlinedButton(onPressed: _manual, child: const Text('Enter manually')),
      ],
    );
  }
}
