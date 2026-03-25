import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../../core/database/database_provider.dart';
import 'faith_providers.dart';
import 'faith_settings.dart';

const fastKinds = {
  'ramadan': 'Ramadan',
  'sunnah': 'Sunnah',
  'qada': 'Making up (qada)',
  'nafl': 'Voluntary',
};

/// A short note about [day] for fasting, or null for an ordinary day.
/// [h] is the (offset-adjusted) Hijri date of that day.
({String text, bool forbidden})? fastingNote(DateTime day, HijriCalendar h) {
  final m = h.hMonth, d = h.hDay;
  if (m == 10 && d == 1) return (text: 'Eid al-Fitr: no fasting today', forbidden: true);
  if (m == 12 && d == 10) return (text: 'Eid al-Adha: no fasting today', forbidden: true);
  if (m == 12 && d >= 11 && d <= 13) {
    return (text: 'Days of Tashreeq: no fasting today', forbidden: true);
  }
  if (m == 9) return (text: 'Ramadan, day $d', forbidden: false);
  if (m == 12 && d == 9) return (text: 'Day of Arafah', forbidden: false);
  if (m == 1 && (d == 9 || d == 10)) return (text: 'Tasu‘a / Ashura', forbidden: false);
  if (d >= 13 && d <= 15) return (text: 'White days (13–15)', forbidden: false);
  if (m == 10) return (text: 'Six days of Shawwal', forbidden: false);
  if (day.weekday == DateTime.monday) return (text: 'Monday sunnah fast', forbidden: false);
  if (day.weekday == DateTime.thursday) {
    return (text: 'Thursday sunnah fast', forbidden: false);
  }
  return null;
}

class FastingScreen extends ConsumerWidget {
  const FastingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final hijri = ref.watch(hijriTodayProvider);
    final offset = ref.watch(faithSettingsProvider).hijriOffset;
    final fasts = ref.watch(fastsProvider).value ?? const [];
    final todayFast =
        fasts.where((f) => f.day == today).map((f) => f.kind).firstOrNull;
    final note = fastingNote(today, hijri);
    final yearCount = fasts.where((f) => f.day.year == today.year).length;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    // Ramadan progress: Ramadan fasts logged within this Hijri month.
    int? ramadanDone;
    if (hijri.hMonth == 9) {
      final start = today.subtract(Duration(days: hijri.hDay - 1));
      ramadanDone = fasts
          .where((f) => f.kind == 'ramadan' && !f.day.isBefore(start))
          .length;
    }

    // The next 14 days that carry a sunnah note.
    final upcoming = [
      for (var i = 1; i <= 14; i++)
        () {
          final d = today.add(Duration(days: i));
          final n = fastingNote(
              d, HijriCalendar.fromDate(d.add(Duration(days: offset))));
          return n == null ? null : (day: d, note: n);
        }(),
    ].whereType<({DateTime day, ({String text, bool forbidden}) note})>();

    return Scaffold(
      appBar: AppBar(title: const Text('Fasting')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Today', style: t.labelLarge),
                  Text(hijri.toFormat('dd MMMM yyyy'), style: t.titleLarge),
                  if (note != null) ...[
                    const SizedBox(height: 4),
                    Text(note.text,
                        style: t.bodyLarge?.copyWith(
                            color: note.forbidden ? scheme.error : null,
                            fontWeight: FontWeight.w700)),
                  ],
                  const SizedBox(height: 16),
                  if (note?.forbidden != true)
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final e in fastKinds.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected: todayFast == e.key,
                          onSelected: (sel) => ref
                              .read(databaseProvider)
                              .setFast(today, sel ? e.key : null),
                        ),
                    ]),
                ],
              ),
            ),
          ),
          if (ramadanDone != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ramadan', style: t.titleMedium),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: ramadanDone / 30,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 8),
                    Text('$ramadanDone fasts logged this Ramadan'),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_available),
              title: Text('$yearCount fasts in ${today.year}'),
            ),
          ),
          const SizedBox(height: 20),
          Text('Coming up', style: t.titleMedium),
          for (final u in upcoming)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(u.note.forbidden
                  ? Icons.block
                  : Icons.nightlight_outlined),
              title: Text(u.note.text),
              subtitle: Text(DateFormat('EEEE d MMM').format(u.day)),
            ),
          const SizedBox(height: 12),
          Text(
            'Hijri dates are calculated and can differ from your local '
            'moonsighting by a day. Adjust in Faith settings.',
            style: t.bodySmall,
          ),
          if (fasts.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('History', style: t.titleMedium),
            for (final f in fasts.take(60))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(DateFormat('EEE d MMM yyyy').format(f.day)),
                subtitle: Text(fastKinds[f.kind] ?? f.kind),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Remove',
                  onPressed: () =>
                      ref.read(databaseProvider).setFast(f.day, null),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
