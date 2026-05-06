import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';
import 'routine_logic.dart';
import 'routine_providers.dart';

/// One row of the timeline (used by the full screen and the Home card).
class TimelineTile extends ConsumerWidget {
  const TimelineTile({super.key, required this.item, this.isNow = false});
  final TimelineItem item;
  final bool isNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(doneTodayProvider).value ?? const <int>{};
    final today = ref.watch(todayProvider);
    final scheme = Theme.of(context).colorScheme;
    final color = Color(item.routine.colorValue);

    final step = item.step;
    final Widget leading;
    final String? subtitle;
    VoidCallback? onTap;

    if (step != null) {
      final isDone = done.contains(step.id);
      leading = Checkbox(
        value: isDone,
        activeColor: color,
        onChanged: (v) =>
            ref.read(databaseProvider).setStepDone(step.id, today, v ?? false),
      );
      subtitle = step.note;
      onTap = step.link != null
          ? () => context.push(step.link!)
          : () =>
                ref.read(databaseProvider).setStepDone(step.id, today, !isDone);
    } else {
      final n = item.routineSteps.where((s) => done.contains(s.id)).length;
      final total = item.routineSteps.length;
      leading = SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: total == 0 ? 0 : n / total,
              color: color,
              strokeWidth: 4,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
            Center(child: Text(item.routine.emoji ?? '✨')),
          ],
        ),
      );
      subtitle = '$n of $total steps';
      onTap = () => context.push('/routines/${item.routine.id}/play');
    }

    // The tint goes on a Material so ListTile's ink ripple stays visible.
    return Material(
      color: isNow ? color.withValues(alpha: 0.12) : Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: isNow ? color : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: ListTile(
          leading: leading,
          title: Text(
            item.title,
            style: TextStyle(
              fontWeight: isNow ? FontWeight.w800 : FontWeight.w600,
              decoration: step != null && done.contains(step.id)
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
          subtitle: subtitle == null
              ? null
              : Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMinutes(item.minutes),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              if (isNow)
                Text(
                  'Now',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color, fontWeight: FontWeight.w800),
                ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Full-day timeline, opened scrolled to "now".
class DayPlanScreen extends ConsumerWidget {
  const DayPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(todayTimelineProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final current = currentIndex(items, now);
    final done = ref.watch(doneTodayProvider).value ?? const <int>{};
    final stepItems = items.where((i) => i.step != null);
    final doneCount = stepItems.where((i) => done.contains(i.step!.id)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today’s plan'),
        actions: [
          IconButton(
            tooltip: 'Routines',
            icon: const Icon(Icons.list_alt),
            onPressed: () => context.push('/routines'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const _NoPlan()
          : Column(
              children: [
                if (stepItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Row(
                      children: [
                        Text('$doneCount of ${stepItems.length} done'),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: doneCount / stepItems.length,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ScrollablePositionedList.builder(
                    initialScrollIndex: (current - 1).clamp(
                      0,
                      items.length - 1,
                    ),
                    itemCount: items.length,
                    padding: const EdgeInsets.only(bottom: 32),
                    itemBuilder: (_, i) =>
                        TimelineTile(item: items[i], isNow: i == current),
                  ),
                ),
              ],
            ),
    );
  }
}

class _NoPlan extends StatelessWidget {
  const _NoPlan();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🗓️', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text(
              'Nothing is scheduled today. Add a routine with times, like '
              '“Early riser day”, to see your day here.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push('/routines'),
              child: const Text('Go to routines'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact "now and next" card for the Home screen.
class DayPlanCard extends ConsumerWidget {
  const DayPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(todayTimelineProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final t = Theme.of(context).textTheme;

    if (items.isEmpty) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.view_timeline_outlined),
          title: const Text('Plan your day'),
          subtitle: const Text('Add routines and see your day at a glance'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/routines'),
        ),
      );
    }
    final current = currentIndex(items, now);
    final start = current < 0 ? 0 : current;
    final shown = items.skip(start).take(4).toList();

    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text('Today’s plan', style: t.titleMedium),
            trailing: TextButton(
              onPressed: () => context.push('/plan'),
              child: const Text('Full day'),
            ),
          ),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text('That’s everything for today.'),
            ),
          for (var k = 0; k < shown.length; k++)
            TimelineTile(item: shown[k], isNow: start + k == current),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
