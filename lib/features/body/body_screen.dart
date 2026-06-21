import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';
import '../routines/routine_editors.dart' show routineColors;
import 'body_providers.dart';
import 'plan_screens.dart';
import 'program_library.dart';
import 'program_screens.dart';
import 'workout_logic.dart';
import 'workout_templates.dart';

class BodyScreen extends ConsumerWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeWorkoutProvider).value;
    final plans = ref.watch(workoutTemplatesProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text('Body', style: t.headlineMedium),
            const SizedBox(height: 12),
            if (active != null) ...[
              Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.play_circle_fill, size: 36),
                  title: Text('Resume ${active.name}'),
                  subtitle: Text(
                      'Started ${DateFormat.jm().format(active.startedAt)}'),
