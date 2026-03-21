import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'faith_settings.dart';
import 'location_setup.dart';
import 'prayer_alerts_section.dart';
import 'quran/quran_screens.dart';

class FaithSettingsScreen extends ConsumerWidget {
  const FaithSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(faithSettingsProvider);
    final n = ref.read(faithSettingsProvider.notifier);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Faith settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Location', style: t.titleMedium),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined),
            title: Text(s.hasLocation ? (s.placeName ?? 'Saved location') : 'Not set'),
            subtitle: s.hasLocation
                ? Text('${s.latitude!.toStringAsFixed(4)}, '
                    '${s.longitude!.toStringAsFixed(4)}')
                : null,
          ),
          const Align(alignment: Alignment.centerLeft, child: LocationButtons()),
          const Divider(height: 32),
          Text('Prayer times', style: t.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: s.methodKey,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Calculation method'),
