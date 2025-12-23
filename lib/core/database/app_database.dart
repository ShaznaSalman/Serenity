import 'package:drift/drift.dart';

import '../../features/body/exercise_library.dart';
import '../../features/body/program_library.dart';
import 'connection/connection.dart';
import 'streak.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Normalizes a timestamp to local midnight (the "day bucket").
DateTime dayOf(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

@DriftDatabase(
  tables: [
    Moods,
    JournalEntries,
    Habits,
    HabitLogs,
    GratitudeEntries,
    BreathingSessions,
    SalahLogs,
    QuranBookmarks,
    QuranSessions,
    DhikrLogs,
    FastLogs,
    CustomDuas,
    Routines,
    RoutineSteps,
    StepCompletions,
    Exercises,
    WorkoutTemplates,
    TemplateExercises,
    Workouts,
    WorkoutSets,
    ProgramEnrollments,
    OneRepMaxes,
    YogaSessions,
    SavedYogaFlows,
  ],
