import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'mood_providers.dart';
import 'mood_scale.dart';

class MoodScreen extends ConsumerWidget {
  const MoodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentMoodsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mood')),
      body: recent.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
        data: (moods) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            const _MoodCheckInCard(),
            const SizedBox(height: 20),
            if (moods.length >= 2) ...[
              Text('Last ${moods.length} check-ins',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _MoodTrendChart(moods: moods.reversed.toList()),
              const SizedBox(height: 20),
            ],
            Text('History', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (moods.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('No check-ins yet. How are you feeling?'),
                ),
              )
            else
              ...moods.map((m) => _MoodTile(mood: m)),
          ],
        ),
      ),
    );
  }
}

/// The 5-emoji quick check-in used on the Mood screen and the dashboard.
class MoodCheckIn extends ConsumerWidget {
  const MoodCheckIn({super.key, this.onLogged});
  final VoidCallback? onLogged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: moodLevels.map((level) {
        return _MoodButton(
          level: level,
          onTap: () async {
            await ref.read(databaseProvider).insertMood(
                  MoodsCompanion.insert(
                    createdAt: DateTime.now(),
                    score: level.score,
                  ),
                );
            onLogged?.call();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text('Logged: ${level.label} ${level.emoji}'),
                ),
              );
            }
          },
        );
      }).toList(),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({required this.level, required this.onTap});
  final MoodLevel level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: level.color.withValues(alpha: 0.18),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(level.emoji,
                  style: const TextStyle(fontSize: 28)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(level.label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _MoodCheckInCard extends StatelessWidget {
  const _MoodCheckInCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How are you feeling right now?',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            const MoodCheckIn(),
          ],
        ),
      ),
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({required this.mood});
  final Mood mood;

  @override
  Widget build(BuildContext context) {
    final level = moodFor(mood.score);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: level.color.withValues(alpha: 0.2),
        child: Text(level.emoji, style: const TextStyle(fontSize: 20)),
      ),
      title: Text(level.label),
      subtitle: mood.note != null ? Text(mood.note!) : null,
      trailing: Text(
        DateFormat('MMM d, h:mm a').format(mood.createdAt),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _MoodTrendChart extends StatelessWidget {
  const _MoodTrendChart({required this.moods});
  final List<Mood> moods; // oldest -> newest

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spots = [
      for (var i = 0; i < moods.length; i++)
        FlSpot(i.toDouble(), moods[i].score.toDouble()),
    ];
    return SizedBox(
      height: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 16, 12),
          child: LineChart(
            LineChartData(
              minY: 1,
              maxY: 5,
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineTouchData: const LineTouchData(enabled: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: scheme.primary,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: scheme.primary.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
