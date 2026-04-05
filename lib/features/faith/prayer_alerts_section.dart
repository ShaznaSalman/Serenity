import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'faith_providers.dart';
import 'faith_settings.dart';
import 'prayer_alerts.dart';

/// "Prayer reminders" block for the Faith settings screen.
class PrayerAlertsSection extends ConsumerStatefulWidget {
  const PrayerAlertsSection({super.key});

  @override
  ConsumerState<PrayerAlertsSection> createState() =>
      _PrayerAlertsSectionState();
}

class _PrayerAlertsSectionState extends ConsumerState<PrayerAlertsSection>
    with WidgetsBindingObserver {
  bool? _exact;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkExact();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Re-check after the user returns from the system "Alarms" screen.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkExact(resync: true);
  }

  Future<void> _checkExact({bool resync = false}) async {
    final exact = await PrayerAlertService.instance.canScheduleExact();
    if (!mounted) return;
    if (resync && exact != _exact) {
      // Switch existing reminders between exact and approximate timing.
      ref.invalidate(prayerAlertSyncProvider);
    }
    setState(() => _exact = exact);
  }

  Future<void> _toggle(String key, bool on) async {
    final alerts = ref.read(prayerAlertSettingsProvider);
    final next = {...alerts.enabled};
    if (on) {
      if (!alerts.anyEnabled) {
        final granted = await PrayerAlertService.instance.requestPermission();
        if (!granted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Notifications are blocked for Serenity. '
                    'Allow them in Android settings to get reminders.')));
          }
          return;
        }
      }
      next.add(key);
    } else {
      next.remove(key);
    }
    await ref.read(prayerAlertSettingsProvider.notifier).setEnabled(next);
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(prayerAlertSettingsProvider);
    final hasLocation = ref.watch(faithSettingsProvider).hasLocation;
    final t = Theme.of(context).textTheme;

    if (kIsWeb) {
      return const ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.notifications_off_outlined),
        title: Text('Prayer reminders'),
        subtitle: Text('Reminders work in the phone app. A browser can’t '
            'notify you while the page is closed.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Prayer reminders', style: t.titleMedium),
        const SizedBox(height: 4),
        Text(
          hasLocation
              ? 'Get a notification for the prayers you choose.'
              : 'Set your location first to get reminders.',
          style: t.bodySmall,
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (key, label, _) in fardPrayers)
            FilterChip(
              label: Text(label),
              selected: alerts.enabled.contains(key),
              onSelected: hasLocation ? (v) => _toggle(key, v) : null,
            ),
        ]),
        if (alerts.anyEnabled) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: alerts.minutesBefore,
            decoration: const InputDecoration(labelText: 'Remind me'),
            items: const [
              DropdownMenuItem(value: 0, child: Text('When the prayer begins')),
              DropdownMenuItem(value: 5, child: Text('5 minutes before')),
              DropdownMenuItem(value: 10, child: Text('10 minutes before')),
              DropdownMenuItem(value: 15, child: Text('15 minutes before')),
              DropdownMenuItem(value: 30, child: Text('30 minutes before')),
            ],
            onChanged: (v) => v == null
                ? null
                : ref
                    .read(prayerAlertSettingsProvider.notifier)
                    .setMinutesBefore(v),
          ),
          if (_exact == false) ...[
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: ListTile(
                leading: const Icon(Icons.alarm),
                title: const Text('Reminders may arrive a few minutes late'),
                subtitle: const Text(
                    'Allow "Alarms & reminders" so they fire on time.'),
                trailing: TextButton(
                  onPressed: PrayerAlertService.instance.requestExact,
                  child: const Text('Allow'),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Reminders are planned $alertDays days ahead and refreshed each '
            'time you open the app.',
            style: t.bodySmall,
          ),
        ],
      ],
    );
  }
}
