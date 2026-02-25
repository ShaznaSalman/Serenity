import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../core/voice.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Voice', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Spoken cues'),
              subtitle: const Text(
                  'Announce steps, timers and rest in workouts and routines. '
                  'Uses your phone’s own voice, offline.'),
              value: ref.watch(voiceEnabledProvider),
              onChanged: (v) {
                ref.read(voiceEnabledProvider.notifier).set(v);
                if (v) ref.read(voiceCoachProvider).say('Voice cues on');
              },
            ),
          ),
          const SizedBox(height: 16),
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: mode,
              onChanged: (m) {
                if (m != null) ref.read(themeModeProvider.notifier).set(m);
              },
              child: const Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text('System default'),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text('Light'),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: Text('Dark'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Your data stays on this device'),
              subtitle: Text(
                'Serenity stores everything locally. Nothing is sent to a '
                'server and no account is required.',
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.favorite_outline),
              title: Text('Serenity'),
              subtitle: Text('Version 0.1.0 — a gentle self-care companion.'),
            ),
          ),
        ],
      ),
    );
  }
}
