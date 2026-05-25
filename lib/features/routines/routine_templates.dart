import 'package:drift/drift.dart' show Value;

import '../../core/database/app_database.dart';

/// A ready-made routine the user can add and then edit freely.
class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.description,
    required this.steps,
  });
  final String id;
  final String name;
  final String emoji;
  final int color;
  final String description;
  final List<StepTemplate> steps;
