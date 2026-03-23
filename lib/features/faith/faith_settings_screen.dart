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
            items: [
              for (final m in PrayerMethod.all)
                DropdownMenuItem(value: m.key, child: Text(m.label)),
            ],
            onChanged: (v) => v == null ? null : n.setMethod(v),
          ),
          const SizedBox(height: 16),
          Text('Asr time', style: t.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text("Shafi'i / standard")),
              ButtonSegment(value: true, label: Text('Hanafi')),
            ],
            selected: {s.hanafiAsr},
            onSelectionChanged: (v) => n.setHanafiAsr(v.first),
          ),
          const SizedBox(height: 8),
          Text(
            'Times are calculated on your phone. If your local mosque differs '
            'by a few minutes, try another method.',
            style: t.bodySmall,
          ),
          const Divider(height: 32),
          const PrayerAlertsSection(),
          const Divider(height: 32),
          Text('Hijri date', style: t.titleMedium),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Adjust by days'),
            subtitle: const Text('Match your local moonsighting'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  onPressed: () => n.setHijriOffset(s.hijriOffset - 1),
                  icon: const Icon(Icons.remove)),
              Text(s.hijriOffset > 0 ? '+${s.hijriOffset}' : '${s.hijriOffset}',
                  style: t.titleMedium),
              IconButton(
                  onPressed: () => n.setHijriOffset(s.hijriOffset + 1),
                  icon: const Icon(Icons.add)),
            ]),
          ),
          const Divider(height: 32),
          Text('Quran', style: t.titleMedium),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Daily reading goal'),
            subtitle: Text('${s.quranGoalMinutes} minutes'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  onPressed: () => n.setQuranGoal(s.quranGoalMinutes - 5),
                  icon: const Icon(Icons.remove)),
              IconButton(
                  onPressed: () => n.setQuranGoal(s.quranGoalMinutes + 5),
                  icon: const Icon(Icons.add)),
            ]),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show English translation'),
            value: s.showTranslation,
            onChanged: n.setShowTranslation,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: const Text('About the Quran text'),
            onTap: () => showQuranCredit(context),
          ),
        ],
      ),
    );
  }
}
