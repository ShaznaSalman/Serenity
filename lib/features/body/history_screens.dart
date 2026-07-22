import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'body_providers.dart';
import 'workout_logic.dart';

class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(finishedWorkoutsProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Workout history')),
      body: workouts == null
          ? const Center(child: CircularProgressIndicator())
          : workouts.isEmpty
              ? const Center(child: Text('Finished workouts show up here.'))
              : ListView.builder(
                  itemCount: workouts.length,
                  itemBuilder: (_, i) {
                    final w = workouts[i];
                    final mins =
                        w.endedAt!.difference(w.startedAt).inMinutes;
                    return ListTile(
                      leading: const Icon(Icons.fitness_center),
                      title: Text(w.name),
                      subtitle: Text(
                          '${DateFormat('EEE d MMM yyyy, h:mm a').format(w.startedAt)} · $mins min'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/body/workouts/${w.id}'),
                    );
                  },
                ),
    );
