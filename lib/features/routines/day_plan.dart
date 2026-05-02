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
