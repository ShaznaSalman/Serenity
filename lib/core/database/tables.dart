import 'package:drift/drift.dart';

/// Daily mood check-ins. [score] is 1 (low) .. 5 (great).
class Moods extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get score => integer()();
  TextColumn get note => text().nullable()();
}

/// Free-form journal entries, optionally tagged with a mood score.
class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();
  IntColumn get moodScore => integer().nullable()();
}

/// A trackable self-care habit (water, sleep, meditate, gym, ...).
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get emoji => text().nullable()();
  IntColumn get colorValue => integer()(); // ARGB int
  IntColumn get targetPerDay => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// One completion record for a habit on a given day.
class HabitLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId =>
      integer().references(Habits, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get day => dateTime()(); // normalized to midnight
  IntColumn get count => integer().withDefault(const Constant(1))();
}

/// Short daily gratitude notes.
