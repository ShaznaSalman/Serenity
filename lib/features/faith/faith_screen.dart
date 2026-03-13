import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/database_provider.dart';
import 'faith_providers.dart';
import 'faith_settings.dart';
import 'location_setup.dart';
import 'prayer_alerts.dart';

/// Faith hub: today's prayers, next-prayer countdown, and the tools.
class FaithScreen extends ConsumerWidget {
  const FaithScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(faithSettingsProvider);
    final hijri = ref.watch(hijriTodayProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Faith', style: t.headlineMedium),
                    Text(
                      '${hijri.toFormat('dd MMMM yyyy')} AH · '
                      '${DateFormat('EEE d MMM').format(DateTime.now())}',
                      style: t.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Faith settings',
                icon: const Icon(Icons.tune),
                onPressed: () => context.push('/faith/settings'),
              ),
            ]),
            const SizedBox(height: 16),
            if (!settings.hasLocation)
              const SizedBox(height: 380, child: LocationSetupCard())
            else ...[
              const _NextPrayerCard()
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
              const _RemindersPrompt(),
              const SizedBox(height: 12),
              const _TodayPrayers(),
              const SizedBox(height: 12),
              const _WeekGrid(),
            ],
            const SizedBox(height: 12),
            const _QuranGoalCard(),
            const SizedBox(height: 12),
            const _ToolsGrid(),
          ],
        ),
      ),
    );
  }
}

class _NextPrayerCard extends ConsumerWidget {
  const _NextPrayerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextPrayerProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final place = ref.watch(faithSettingsProvider).placeName;
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    if (next == null) return const SizedBox.shrink();
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Next prayer', style: t.labelLarge),
                Text(next.label,
                    style: t.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                Text('at ${DateFormat.jm().format(next.time)}'
                    '${place != null ? ' · $place' : ''}'),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('in', style: t.labelLarge),
              Text(formatCountdown(next.time.difference(now)),
                  style:
                      t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ]),
      ),
    );
  }
}

/// Nudges the user toward prayer reminders until they turn any on.
class _RemindersPrompt extends ConsumerWidget {
  const _RemindersPrompt();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb || ref.watch(prayerAlertSettingsProvider).anyEnabled) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: const Text('Get prayer reminders'),
          subtitle: const Text('Choose which prayers to be notified for'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/faith/settings'),
        ),
      ),
    );
  }
}

class _TodayPrayers extends ConsumerWidget {
  const _TodayPrayers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final times = ref.watch(todayPrayerTimesProvider);
    final today = ref.watch(todayProvider);
    final marks = ref.watch(salahWeekProvider).value ?? const {};
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    if (times == null) return const SizedBox.shrink();

    final rows = <(String, String, DateTime)>[
      ('fajr', 'Fajr', times.fajr),
      ('sunrise', 'Sunrise', times.sunrise),
      for (final (k, l, _) in fardPrayers.skip(1)) (k, l, times.timeOf(k)),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: [
          for (final (key, label, time) in rows)
            Builder(builder: (context) {
              final isSunrise = key == 'sunrise';
              final status = marks[(today, key)];
              final started = !time.isAfter(now);
              return ListTile(
                dense: true,
                leading: Icon(
                  isSunrise
                      ? Icons.wb_twilight
                      : switch (status) {
                          'prayed' => Icons.check_circle,
                          'late' => Icons.schedule,
                          _ => Icons.radio_button_unchecked,
                        },
                  color: isSunrise
                      ? scheme.outline
                      : switch (status) {
                          'prayed' => scheme.primary,
                          'late' => scheme.tertiary,
                          _ => started ? scheme.onSurface : scheme.outline,
                        },
                ),
                title: Text(label,
                    style: TextStyle(
                        fontWeight:
                            isSunrise ? FontWeight.w400 : FontWeight.w700,
                        color: isSunrise ? scheme.onSurfaceVariant : null)),
                subtitle: !isSunrise && status == 'late'
                    ? const Text('Prayed late')
                    : null,
                trailing: Text(DateFormat.jm().format(time),
                    style: Theme.of(context).textTheme.titleSmall),
                onTap: isSunrise
                    ? null
                    : () => ref.read(databaseProvider).cycleSalah(today, key),
              );
            }),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text('Tap a prayer to mark it prayed, tap again for late.',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ]),
      ),
    );
  }
}

class _WeekGrid extends ConsumerWidget {
  const _WeekGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final marks = ref.watch(salahWeekProvider).value ?? const {};
    final scheme = Theme.of(context).colorScheme;
    final days = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final done = marks.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This week · $done of 35 prayers',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final d in days)
                  Column(children: [
                    Text(DateFormat('E').format(d).substring(0, 2),
                        style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 4),
                    for (final (k, _, _) in fardPrayers)
                      Container(
                        width: 22,
                        height: 10,
                        margin: const EdgeInsets.only(bottom: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: switch (marks[(d, k)]) {
                            'prayed' => scheme.primary,
                            'late' => scheme.tertiary,
                            _ => scheme.surfaceContainerHighest,
                          },
                        ),
                      ),
                  ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuranGoalCard extends ConsumerWidget {
  const _QuranGoalCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secs = ref.watch(quranSecondsTodayProvider).value ?? 0;
    final goal = ref.watch(faithSettingsProvider).quranGoalMinutes;
    final mins = secs ~/ 60;
    return Card(
      child: InkWell(
        onTap: () => context.push('/faith/quran'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(fit: StackFit.expand, children: [
                CircularProgressIndicator(
                  value: (mins / goal).clamp(0, 1).toDouble(),
                  strokeWidth: 6,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                ),
                const Center(child: Icon(Icons.menu_book)),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quran today',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(mins >= goal
                      ? 'Goal reached: $mins min'
                      : '$mins of $goal min'),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}

class _ToolsGrid extends StatelessWidget {
  const _ToolsGrid();

  @override
  Widget build(BuildContext context) {
    const tools = [
      (Icons.menu_book, 'Quran', '/faith/quran'),
      (Icons.explore_outlined, 'Qibla', '/faith/qibla'),
      (Icons.touch_app_outlined, 'Tasbih', '/faith/tasbih'),
      (Icons.volunteer_activism_outlined, 'Duas', '/faith/duas'),
      (Icons.nightlight_outlined, 'Fasting', '/faith/fasting'),
      (Icons.tune, 'Settings', '/faith/settings'),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.1,
      children: [
        for (final (icon, label, path) in tools)
          Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              onTap: () => context.push(path),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 30),
                  const SizedBox(height: 8),
                  Text(label, style: Theme.of(context).textTheme.labelLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
