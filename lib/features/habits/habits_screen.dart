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
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.2),
                child: Text(habit.emoji ?? '✅',
                    style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    FutureBuilder<int>(
                      // Re-fetch whenever today's completion changes.
                      key: ValueKey('${habit.id}-$done'),
                      future:
                          ref.read(databaseProvider).currentStreak(habit.id),
                      builder: (context, snap) {
                        final streak = snap.data ?? 0;
                        return Text(
                          streak > 0
                              ? '🔥 $streak day streak'
                              : 'No streak yet',
                          style: Theme.of(context).textTheme.labelSmall,
                        );
                      },
                    ),
                  ],
                ),
              ),
              Icon(
                done
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: done ? color : Theme.of(context).disabledColor,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.track_changes_outlined, size: 56),
            const SizedBox(height: 16),
            Text('No habits yet',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Add gentle daily habits like water, sleep, or a short walk.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showAddHabit(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _AddHabitSheet(),
  );
}

class _AddHabitSheet extends ConsumerStatefulWidget {
  const _AddHabitSheet();

  @override
  ConsumerState<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<_AddHabitSheet> {
  final _name = TextEditingController();
  String _emoji = _habitEmojis.first;
  int _colorIndex = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    await ref.read(databaseProvider).insertHabit(
          HabitsCompanion.insert(
            name: name,
            colorValue: _habitColors[_colorIndex].toARGB32(),
            createdAt: DateTime.now(),
            emoji: Value(_emoji),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New habit', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration:
                const InputDecoration(hintText: 'e.g. Drink water'),
          ),
          const SizedBox(height: 20),
          Text('Icon', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _habitEmojis.map((e) {
              final selected = e == _emoji;
              return GestureDetector(
                onTap: () => setState(() => _emoji = e),
                child: CircleAvatar(
                  backgroundColor: selected
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Text(e, style: const TextStyle(fontSize: 18)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('Color', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              for (var i = 0; i < _habitColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _colorIndex = i),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _habitColors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 3,
                        color: _colorIndex == i
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _save,
              child: const Text('Add habit'),
            ),
          ),
        ],
      ),
    );
  }
}
