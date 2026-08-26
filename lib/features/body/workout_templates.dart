import 'package:drift/drift.dart' show Value;

import '../../core/database/app_database.dart';

/// One exercise in a starter plan.
class PlanSlot {
  const PlanSlot(this.key,
      {this.sets = 3, this.reps, this.seconds, this.rest = 60, this.note});
  final String key;
  final int sets;
  final int? reps;
  final int? seconds;
  final int rest;
  final String? note;
}

class PlanDef {
  const PlanDef(this.name, this.color, this.slots, {this.note});
  final String name;
  final int color;
