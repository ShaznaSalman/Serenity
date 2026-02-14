import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'habits_providers.dart';

const _habitEmojis = ['💧', '😴', '🏋️', '🧘', '🚶', '📖', '🥗', '☀️', '💊', '✍️'];
const _habitColors = [
  Color(0xFF4DB6AC),
  Color(0xFF7986CB),
  Color(0xFFE57373),
  Color(0xFFFFB74D),
  Color(0xFF81C784),
  Color(0xFFBA68C8),
];

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(activeHabitsProvider);
    final completed = ref.watch(completedTodayProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHabit(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: habits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
        data: (list) {
          if (list.isEmpty) return const _EmptyHabits();
          final doneSet = completed.whenOrNull(data: (s) => s) ?? <int>{};
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final habit = list[i];
              return _HabitTile(
                habit: habit,
                done: doneSet.contains(habit.id),
                onToggle: () => ref
                    .read(databaseProvider)
                    .toggleHabitForDay(habit.id, DateTime.now()),
              );
            },
          );
        },
      ),
    );
  }
}

class _HabitTile extends ConsumerWidget {
  const _HabitTile({
    required this.habit,
    required this.done,
    required this.onToggle,
  });
  final Habit habit;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(habit.colorValue);
    return Card(
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
