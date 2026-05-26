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

  bool get isDayPlan => steps.any((s) => s.time != null || s.anchor != null);
}

class StepTemplate {
  const StepTemplate(
    this.title, {
    this.time,
    this.anchor,
    this.offset = 0,
    this.seconds,
    this.note,
    this.link,
  });
  final String title;

  /// "HH:MM" fixed time (also the fallback for anchored steps).
  final String? time;
  final String? anchor;
  final int offset;
