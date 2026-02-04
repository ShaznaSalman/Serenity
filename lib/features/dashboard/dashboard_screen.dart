import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../affirmations/affirmations.dart';
import '../mood/mood_providers.dart';
import '../mood/mood_scale.dart';
import '../mood/mood_screen.dart';
import '../routines/day_plan.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final affirmation = ref.watch(dailyAffirmationProvider);
    final todayMood = ref.watch(todayMoodProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(_greeting(),
                style: Theme.of(context).textTheme.headlineMedium),
            Text(
              'Take a moment for yourself today.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),

            // Daily affirmation
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wb_sunny_outlined, size: 18),
                        const SizedBox(width: 8),
                        Text('Today’s affirmation',
                            style: Theme.of(context).textTheme.labelLarge),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      affirmation,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(height: 1.3),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: 16),

            // Today's plan: now and next
            const DayPlanCard(),
            const SizedBox(height: 16),

            // Mood check-in / today's mood
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: todayMood.when(
                  loading: () => const SizedBox(
                    height: 60,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => Text('Error: $e'),
                  data: (mood) {
                    if (mood == null) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('How are you feeling?',
                              style:
                                  Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 16),
                          const MoodCheckIn(),
                        ],
                      );
                    }
                    final level = moodFor(mood.score);
                    return Row(
                      children: [
                        Text(level.emoji,
                            style: const TextStyle(fontSize: 40)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Today you’re feeling',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium),
                              Text(level.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/mood'),
                          child: const Text('Update'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text('Quick actions',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _QuickAction(
                  icon: Icons.air,
                  label: 'Breathe',
                  color: const Color(0xFF4DB6AC),
                  onTap: () => context.push('/breathing'),
                ),
                _QuickAction(
                  icon: Icons.list_alt,
                  label: 'Routines',
                  color: const Color(0xFF7986CB),
                  onTap: () => context.push('/routines'),
                ),
                _QuickAction(
                  icon: Icons.fitness_center,
                  label: 'Workout',
                  color: const Color(0xFF81C784),
                  onTap: () => context.go('/body'),
                ),
                _QuickAction(
                  icon: Icons.mood,
                  label: 'Mood',
                  color: const Color(0xFFFFB74D),
                  onTap: () => context.push('/mood'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.14),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.25),
                child: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
              ),
              const SizedBox(width: 12),
              // Shrinks rather than overflows on narrow phones / large text.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(label,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
