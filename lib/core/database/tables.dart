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
class GratitudeEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get content => text()();
}

/// Completed breathing / meditation sessions, for streaks and stats.
class BreathingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get technique => text()();
  IntColumn get durationSeconds => integer()();
}

// ------------------------------------------------------------------ Faith

/// One of the five daily prayers marked for a given day.
/// [prayer] is `fajr|dhuhr|asr|maghrib|isha`; [status] is `prayed|late`.
class SalahLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day => dateTime()(); // normalized to midnight
  TextColumn get prayer => text()();
  TextColumn get status => text().withDefault(const Constant('prayed'))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {day, prayer},
      ];
}

/// A bookmarked ayah in the Quran reader.
class QuranBookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get note => text().nullable()();
}

/// Time spent reading the Quran, for the daily reading goal.
class QuranSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get seconds => integer()();
  IntColumn get surah => integer().nullable()();
}

/// A saved tasbih/dhikr session.
class DhikrLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get phrase => text()();
  IntColumn get count => integer()();
}

/// A day the user fasted. [kind] is `ramadan|sunnah|qada|nafl`.
class FastLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get day => dateTime().unique()(); // normalized to midnight
  TextColumn get kind => text()();
}

/// Duas the user adds themselves.
class CustomDuas extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  TextColumn get arabic => text().nullable()();
  TextColumn get translation => text()();
  TextColumn get category => text().withDefault(const Constant('My duas'))();
}

// --------------------------------------------------------------- Routines

/// A named sequence of steps (morning routine, "my day", hourly break...).
///
/// A routine can have its own start time ([timeOfDay] minutes after
/// midnight, or anchored to a prayer via [anchor] + [offsetMinutes]); then it
/// shows on Today's timeline as one entry that opens the player.
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get emoji => text().nullable()();
  IntColumn get colorValue => integer()(); // ARGB
  /// Weekdays it runs on: bit (weekday - 1), Monday = bit 0. 127 = every day.
  IntColumn get days => integer().withDefault(const Constant(127))();
  IntColumn get timeOfDay => integer().nullable()();
  TextColumn get anchor => text().nullable()(); // fajr|sunrise|dhuhr|asr|maghrib|isha
  IntColumn get offsetMinutes => integer().withDefault(const Constant(0))();
  BoolColumn get remind => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// One step of a routine. Timed steps (own [timeOfDay] or [anchor]) appear
/// individually on Today's timeline.
class RoutineSteps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId =>
      integer().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  TextColumn get note => text().nullable()();
  /// Timer for the player, if the step has a set length.
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get timeOfDay => integer().nullable()();
  TextColumn get anchor => text().nullable()();
  IntColumn get offsetMinutes => integer().withDefault(const Constant(0))();
  BoolColumn get remind => boolean().withDefault(const Constant(false))();
  /// Optional in-app route to open from this step (e.g. `/faith/quran`).
  TextColumn get link => text().nullable()();
}

/// A step ticked off on a given day.
class StepCompletions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get stepId =>
      integer().references(RoutineSteps, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get day => dateTime()(); // normalized to midnight
  DateTimeColumn get doneAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {stepId, day},
      ];
}

// ---------------------------------------------------------------- Workouts

/// An exercise: built-in (seeded from code, [key] set) or user-created.
/// [kind] decides what a set records:
/// `weight_reps` | `reps` | `time` | `distance_time`.
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().nullable().unique()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get primaryMuscle => text()();
  /// Comma-separated muscle keys.
  TextColumn get secondaryMuscles => text().withDefault(const Constant(''))();
  TextColumn get equipment => text()();
  TextColumn get kind => text()();
  /// Steps separated by newlines.
  TextColumn get instructions => text().withDefault(const Constant(''))();
  BoolColumn get builtin => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// A saved workout plan ("Upper body + core").
class WorkoutTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get note => text().nullable()();
  IntColumn get colorValue => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

/// One exercise slot in a plan, with its targets.
class TemplateExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId =>
      integer().references(WorkoutTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId =>
      integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get sets => integer().withDefault(const Constant(3))();
  IntColumn get targetReps => integer().nullable()();
  IntColumn get targetSeconds => integer().nullable()();
  RealColumn get targetWeight => real().nullable()();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  TextColumn get note => text().nullable()();
}

/// A logged (or in-progress, when [endedAt] is null) workout session.
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get templateId => integer().nullable().references(
      WorkoutTemplates, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
}

/// One set within a workout. Weight is stored in kg.
/// [setType] is `warmup|normal|drop|failure`.
class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId =>
      integer().references(Workouts, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId =>
      integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  /// Order of the exercise within the workout.
  IntColumn get exerciseOrder => integer()();
  IntColumn get setIndex => integer()();
  TextColumn get setType => text().withDefault(const Constant('normal'))();
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
  RealColumn get distanceKm => real().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  /// Rest after this set, copied from the plan when started from one.
  IntColumn get restSeconds => integer().nullable()();
}

// ---------------------------------------------------------------- Programs

/// The user following a multi-week program (one active at a time).
/// [week] and [day] are 0-based and point at the next session to do.
class ProgramEnrollments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get programKey => text()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get week => integer().withDefault(const Constant(0))();
  IntColumn get day => integer().withDefault(const Constant(0))();
  /// Workout started for the current session; finishing it advances.
  IntColumn get pendingWorkoutId => integer().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get finishedAt => dateTime().nullable()();
}

/// The user's one-rep max per exercise (kg), for %-based programs.
class OneRepMaxes extends Table {
  IntColumn get exerciseId =>
      integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  RealColumn get kg => real()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {exerciseId};
}

// -------------------------------------------------------------------- Yoga

/// A completed (or partly completed) yoga session.
class YogaSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get title => text()();
  TextColumn get style => text()();
  IntColumn get seconds => integer()();
}

/// A built session the user saved to repeat. [steps] is JSON.
class SavedYogaFlows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get style => text()();
  TextColumn get steps => text()();
  DateTimeColumn get createdAt => dateTime()();
}
