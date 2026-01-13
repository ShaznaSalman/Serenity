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
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: Faith module.
            await m.createTable(salahLogs);
            await m.createTable(quranBookmarks);
            await m.createTable(quranSessions);
            await m.createTable(dhikrLogs);
            await m.createTable(fastLogs);
            await m.createTable(customDuas);
          }
          if (from < 3) {
            // v3: Routines and day plan.
            await m.createTable(routines);
            await m.createTable(routineSteps);
            await m.createTable(stepCompletions);
          }
          if (from < 4) {
            // v4: Workouts.
            await m.createTable(exercises);
            await m.createTable(workoutTemplates);
            await m.createTable(templateExercises);
            await m.createTable(workouts);
            await m.createTable(workoutSets);
          }
          if (from < 5) {
            // v5: Programs.
            await m.createTable(programEnrollments);
            await m.createTable(oneRepMaxes);
          }
          if (from < 6) {
            // v6: Yoga.
            await m.createTable(yogaSessions);
            await m.createTable(savedYogaFlows);
          }
        },
        // Needed for ON DELETE CASCADE (e.g. deleting a routine's steps).
        beforeOpen: (_) async {
          await customStatement('PRAGMA foreign_keys = ON');
          await syncBuiltinExercises();
        },
      );

  // ---------------------------------------------------------------- Moods
  Future<int> insertMood(MoodsCompanion mood) => into(moods).insert(mood);

  Stream<List<Mood>> watchRecentMoods({int limit = 30}) {
    return (select(moods)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Stream<Mood?> watchLatestMoodToday() {
    final start = dayOf(DateTime.now());
    final end = start.add(const Duration(days: 1));
    return (select(moods)
          ..where((t) =>
              t.createdAt.isBiggerOrEqualValue(start) &
              t.createdAt.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  // -------------------------------------------------------------- Journal
  Future<int> insertJournalEntry(JournalEntriesCompanion entry) =>
      into(journalEntries).insert(entry);

  Future<bool> deleteJournalEntry(int id) async {
    final count =
        await (delete(journalEntries)..where((t) => t.id.equals(id))).go();
    return count > 0;
  }

  Stream<List<JournalEntry>> watchJournalEntries() {
    return (select(journalEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  // --------------------------------------------------------------- Habits
  Future<int> insertHabit(HabitsCompanion habit) => into(habits).insert(habit);

  Future<void> archiveHabit(int id) =>
      (update(habits)..where((t) => t.id.equals(id)))
          .write(const HabitsCompanion(archived: Value(true)));

  Stream<List<Habit>> watchActiveHabits() {
    return (select(habits)
          ..where((t) => t.archived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Stream<List<HabitLog>> watchLogsForDay(DateTime day) {
    final d = dayOf(day);
    return (select(habitLogs)..where((t) => t.day.equals(d))).watch();
  }

  /// Toggles a habit's completion for [day]: inserts a log if absent,
  /// removes it if already present.
  Future<void> toggleHabitForDay(int habitId, DateTime day) async {
    final d = dayOf(day);
    final existing = await (select(habitLogs)
          ..where((t) => t.habitId.equals(habitId) & t.day.equals(d)))
        .get();
    if (existing.isEmpty) {
      await into(habitLogs).insert(
        HabitLogsCompanion.insert(habitId: habitId, day: d),
      );
    } else {
      await (delete(habitLogs)
            ..where((t) => t.habitId.equals(habitId) & t.day.equals(d)))
          .go();
    }
  }

  /// Returns the current consecutive-day streak for a habit (ending today).
  Future<int> currentStreak(int habitId) async {
    final logs = await (select(habitLogs)
          ..where((t) => t.habitId.equals(habitId)))
        .get();
    final days = logs.map((l) => dayOf(l.day)).toSet();
    return computeStreak(days, DateTime.now());
  }

  // ------------------------------------------------------------ Gratitude
  Future<int> insertGratitude(GratitudeEntriesCompanion entry) =>
      into(gratitudeEntries).insert(entry);

  Stream<List<GratitudeEntry>> watchGratitude() {
    return (select(gratitudeEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  // ------------------------------------------------------------ Breathing
  Future<int> insertBreathingSession(BreathingSessionsCompanion s) =>
      into(breathingSessions).insert(s);

  // ---------------------------------------------------------------- Salah
  Stream<List<SalahLog>> watchSalahBetween(DateTime from, DateTime to) {
    return (select(salahLogs)
          ..where((t) =>
              t.day.isBiggerOrEqualValue(dayOf(from)) &
              t.day.isSmallerOrEqualValue(dayOf(to))))
        .watch();
  }

  /// Cycles a prayer's mark for [day]: none -> prayed -> late -> none.
  Future<void> cycleSalah(DateTime day, String prayer) async {
    final d = dayOf(day);
    final row = await (select(salahLogs)
          ..where((t) => t.day.equals(d) & t.prayer.equals(prayer)))
        .getSingleOrNull();
    if (row == null) {
      await into(salahLogs).insert(
          SalahLogsCompanion.insert(day: d, prayer: prayer));
    } else if (row.status == 'prayed') {
      await (update(salahLogs)..where((t) => t.id.equals(row.id)))
          .write(const SalahLogsCompanion(status: Value('late')));
    } else {
      await (delete(salahLogs)..where((t) => t.id.equals(row.id))).go();
    }
  }

  // ---------------------------------------------------------------- Quran
  Stream<List<QuranBookmark>> watchBookmarks() {
    return (select(quranBookmarks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Adds a bookmark, or removes it if that ayah is already bookmarked.
  /// Returns true if the ayah is bookmarked afterwards.
  Future<bool> toggleBookmark(int surah, int ayah) async {
    final q = delete(quranBookmarks)
      ..where((t) => t.surah.equals(surah) & t.ayah.equals(ayah));
    if (await q.go() > 0) return false;
    await into(quranBookmarks).insert(QuranBookmarksCompanion.insert(
        surah: surah, ayah: ayah, createdAt: DateTime.now()));
    return true;
  }

  Future<void> addQuranSession(int seconds, int? surah) =>
      into(quranSessions).insert(QuranSessionsCompanion.insert(
          createdAt: DateTime.now(),
          seconds: seconds,
          surah: Value(surah)));

  /// Total seconds of Quran reading logged on [day].
  Stream<int> watchQuranSecondsOn(DateTime day) {
    final start = dayOf(day);
    final end = start.add(const Duration(days: 1));
    final sum = quranSessions.seconds.sum();
    return (selectOnly(quranSessions)
          ..addColumns([sum])
          ..where(quranSessions.createdAt.isBiggerOrEqualValue(start) &
              quranSessions.createdAt.isSmallerThanValue(end)))
        .map((r) => r.read(sum) ?? 0)
        .watchSingle();
  }

  // ---------------------------------------------------------------- Dhikr
  Future<void> addDhikr(String phrase, int count) =>
      into(dhikrLogs).insert(DhikrLogsCompanion.insert(
          createdAt: DateTime.now(), phrase: phrase, count: count));

  Stream<int> watchDhikrCountOn(DateTime day) {
    final start = dayOf(day);
    final end = start.add(const Duration(days: 1));
    final sum = dhikrLogs.count.sum();
    return (selectOnly(dhikrLogs)
          ..addColumns([sum])
          ..where(dhikrLogs.createdAt.isBiggerOrEqualValue(start) &
              dhikrLogs.createdAt.isSmallerThanValue(end)))
        .map((r) => r.read(sum) ?? 0)
        .watchSingle();
  }

  // -------------------------------------------------------------- Fasting
  Stream<List<FastLog>> watchFasts() {
    return (select(fastLogs)..orderBy([(t) => OrderingTerm.desc(t.day)]))
        .watch();
  }

  /// Sets the fast for [day] to [kind], or clears it when [kind] is null.
  Future<void> setFast(DateTime day, String? kind) async {
    final d = dayOf(day);
    await (delete(fastLogs)..where((t) => t.day.equals(d))).go();
    if (kind != null) {
      await into(fastLogs)
          .insert(FastLogsCompanion.insert(day: d, kind: kind));
    }
  }

  // ----------------------------------------------------------------- Duas
  Stream<List<CustomDua>> watchCustomDuas() {
    return (select(customDuas)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<int> insertCustomDua(CustomDuasCompanion d) =>
      into(customDuas).insert(d);

  Future<void> deleteCustomDua(int id) =>
      (delete(customDuas)..where((t) => t.id.equals(id))).go();

  // ------------------------------------------------------------- Routines
  Stream<List<Routine>> watchRoutines() {
    return (select(routines)
          ..where((t) => t.archived.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Stream<Routine?> watchRoutine(int id) =>
      (select(routines)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// All steps of active routines, in routine then position order.
  Stream<List<RoutineStep>> watchActiveSteps() {
    final q = select(routineSteps).join([
      innerJoin(routines, routines.id.equalsExp(routineSteps.routineId)),
    ])
      ..where(routines.archived.equals(false))
      ..orderBy([
        OrderingTerm.asc(routineSteps.routineId),
        OrderingTerm.asc(routineSteps.position),
      ]);
    return q.watch().map((rows) => [for (final r in rows) r.readTable(routineSteps)]);
  }

  Stream<List<RoutineStep>> watchStepsOf(int routineId) {
    return (select(routineSteps)
          ..where((t) => t.routineId.equals(routineId))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .watch();
  }

  /// Creates a routine and its steps (positions are assigned in list order).
  Future<int> createRoutine(
      RoutinesCompanion routine, List<RoutineStepsCompanion> steps) {
    return transaction(() async {
      final maxOrder = routines.sortOrder.max();
      final top = await (selectOnly(routines)..addColumns([maxOrder]))
          .map((r) => r.read(maxOrder))
          .getSingle();
      final id = await into(routines)
          .insert(routine.copyWith(sortOrder: Value((top ?? 0) + 1)));
      for (var i = 0; i < steps.length; i++) {
        await into(routineSteps).insert(
            steps[i].copyWith(routineId: Value(id), position: Value(i)));
      }
      return id;
    });
  }

  Future<void> updateRoutine(int id, RoutinesCompanion data) =>
      (update(routines)..where((t) => t.id.equals(id))).write(data);

  Future<void> deleteRoutine(int id) =>
      (delete(routines)..where((t) => t.id.equals(id))).go();

  /// Adds a step at the end of [routineId].
  Future<int> addStep(int routineId, RoutineStepsCompanion step) async {
    final maxPos = routineSteps.position.max();
    final top = await (selectOnly(routineSteps)
          ..addColumns([maxPos])
          ..where(routineSteps.routineId.equals(routineId)))
        .map((r) => r.read(maxPos))
        .getSingle();
    return into(routineSteps).insert(step.copyWith(
        routineId: Value(routineId), position: Value((top ?? -1) + 1)));
  }

  Future<void> updateStep(int id, RoutineStepsCompanion data) =>
      (update(routineSteps)..where((t) => t.id.equals(id))).write(data);

  Future<void> deleteStep(int id) =>
      (delete(routineSteps)..where((t) => t.id.equals(id))).go();

  /// Persists a new order: [stepIds] in their new sequence.
  Future<void> reorderSteps(List<int> stepIds) => transaction(() async {
        for (var i = 0; i < stepIds.length; i++) {
          await (update(routineSteps)..where((t) => t.id.equals(stepIds[i])))
              .write(RoutineStepsCompanion(position: Value(i)));
        }
      });

  Stream<Set<int>> watchDoneStepIds(DateTime day) {
    final d = dayOf(day);
    return (select(stepCompletions)..where((t) => t.day.equals(d)))
        .watch()
        .map((rows) => {for (final r in rows) r.stepId});
  }

  Future<void> setStepDone(int stepId, DateTime day, bool done) async {
    final d = dayOf(day);
    if (done) {
      await into(stepCompletions).insert(
        StepCompletionsCompanion.insert(
            stepId: stepId, day: d, doneAt: DateTime.now()),
        mode: InsertMode.insertOrIgnore,
      );
    } else {
      await (delete(stepCompletions)
            ..where((t) => t.stepId.equals(stepId) & t.day.equals(d)))
          .go();
    }
  }

  /// Completions since [from] (inclusive), for streaks and stats.
  Stream<List<StepCompletion>> watchCompletionsSince(DateTime from) {
    return (select(stepCompletions)
          ..where((t) => t.day.isBiggerOrEqualValue(dayOf(from))))
        .watch();
  }

  // ------------------------------------------------------------ Exercises
  /// Inserts or refreshes the built-in exercises from [exerciseLibrary],
  /// matched by key. User-created exercises are untouched.
  Future<void> syncBuiltinExercises() => transaction(() async {
        final existing = {
          for (final e in await (select(exercises)
                ..where((t) => t.builtin.equals(true)))
              .get())
            e.key: e,
        };
        for (final d in exerciseLibrary) {
          final data = ExercisesCompanion(
            key: Value(d.key),
            name: Value(d.name),
            primaryMuscle: Value(d.primary),
            secondaryMuscles: Value(d.secondary.join(',')),
            equipment: Value(d.equipment),
            kind: Value(d.kind),
            instructions: Value(d.steps.join('\n')),
            builtin: const Value(true),
          );
          final row = existing[d.key];
          if (row == null) {
            await into(exercises).insert(data);
          } else if (row.name != d.name ||
              row.instructions != d.steps.join('\n') ||
              row.primaryMuscle != d.primary ||
              row.secondaryMuscles != d.secondary.join(',') ||
              row.equipment != d.equipment ||
              row.kind != d.kind) {
            await (update(exercises)..where((t) => t.id.equals(row.id)))
                .write(data);
          }
        }
      });

  Stream<List<Exercise>> watchExercises() {
    return (select(exercises)
          ..where((t) => t.archived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Stream<Exercise?> watchExercise(int id) =>
      (select(exercises)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Exercise?> exerciseByKey(String key) =>
      (select(exercises)..where((t) => t.key.equals(key))).getSingleOrNull();

  Future<int> insertExercise(ExercisesCompanion e) =>
      into(exercises).insert(e);

  // ---------------------------------------------------- Workout templates
  Stream<List<WorkoutTemplate>> watchWorkoutTemplates() {
    return (select(workoutTemplates)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Stream<WorkoutTemplate?> watchWorkoutTemplate(int id) =>
      (select(workoutTemplates)..where((t) => t.id.equals(id)))
          .watchSingleOrNull();

  /// Template slots joined with their exercise, in order.
  Stream<List<(TemplateExercise, Exercise)>> watchTemplateExercises(int id) {
    final q = select(templateExercises).join([
      innerJoin(
          exercises, exercises.id.equalsExp(templateExercises.exerciseId)),
    ])
      ..where(templateExercises.templateId.equals(id))
      ..orderBy([OrderingTerm.asc(templateExercises.position)]);
    return q.watch().map((rows) => [
          for (final r in rows)
            (r.readTable(templateExercises), r.readTable(exercises)),
        ]);
  }

  Future<int> createWorkoutTemplate(WorkoutTemplatesCompanion t,
      List<TemplateExercisesCompanion> slots) {
    return transaction(() async {
      final maxOrder = workoutTemplates.sortOrder.max();
      final top = await (selectOnly(workoutTemplates)..addColumns([maxOrder]))
          .map((r) => r.read(maxOrder))
          .getSingle();
      final id = await into(workoutTemplates)
          .insert(t.copyWith(sortOrder: Value((top ?? 0) + 1)));
      for (var i = 0; i < slots.length; i++) {
        await into(templateExercises).insert(
            slots[i].copyWith(templateId: Value(id), position: Value(i)));
      }
      return id;
    });
  }

  Future<void> updateWorkoutTemplate(int id, WorkoutTemplatesCompanion t) =>
      (update(workoutTemplates)..where((x) => x.id.equals(id))).write(t);

  Future<void> deleteWorkoutTemplate(int id) =>
      (delete(workoutTemplates)..where((t) => t.id.equals(id))).go();

  Future<void> addTemplateExercise(
      int templateId, TemplateExercisesCompanion slot) async {
    final maxPos = templateExercises.position.max();
    final top = await (selectOnly(templateExercises)
          ..addColumns([maxPos])
          ..where(templateExercises.templateId.equals(templateId)))
        .map((r) => r.read(maxPos))
        .getSingle();
    await into(templateExercises).insert(slot.copyWith(
        templateId: Value(templateId), position: Value((top ?? -1) + 1)));
  }

  Future<void> updateTemplateExercise(int id, TemplateExercisesCompanion s) =>
      (update(templateExercises)..where((t) => t.id.equals(id))).write(s);

  Future<void> deleteTemplateExercise(int id) =>
      (delete(templateExercises)..where((t) => t.id.equals(id))).go();

  Future<void> reorderTemplateExercises(List<int> ids) =>
      transaction(() async {
        for (var i = 0; i < ids.length; i++) {
          await (update(templateExercises)..where((t) => t.id.equals(ids[i])))
              .write(TemplateExercisesCompanion(position: Value(i)));
        }
      });

  // ------------------------------------------------------------- Workouts
  /// The unfinished workout, if any (only one is active at a time).
  Stream<Workout?> watchActiveWorkout() {
    return (select(workouts)
          ..where((t) => t.endedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Stream<Workout?> watchWorkout(int id) =>
      (select(workouts)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<Workout>> watchFinishedWorkouts({int limit = 200}) {
    return (select(workouts)
          ..where((t) => t.endedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(limit))
        .watch();
  }

  /// Starts a workout, pre-filling sets from [templateId] if given.
  /// Each planned set takes the weight/reps from the last time that
  /// exercise was done, falling back to the plan's targets.
  Future<int> startWorkout({required String name, int? templateId}) {
    return transaction(() async {
      final id = await into(workouts).insert(WorkoutsCompanion.insert(
        name: name,
        startedAt: DateTime.now(),
        templateId: Value(templateId),
      ));
      if (templateId == null) return id;
      final slots = await (select(templateExercises)
            ..where((t) => t.templateId.equals(templateId))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();
      for (var i = 0; i < slots.length; i++) {
        final slot = slots[i];
        final prev = await lastSetsFor(slot.exerciseId);
        for (var s = 0; s < slot.sets; s++) {
          final p =
              s < prev.length ? prev[s] : (prev.isEmpty ? null : prev.last);
          await into(workoutSets).insert(WorkoutSetsCompanion.insert(
            workoutId: id,
            exerciseId: slot.exerciseId,
            exerciseOrder: i,
            setIndex: s,
            weight: Value(p?.weight ?? slot.targetWeight),
            reps: Value(p?.reps ?? slot.targetReps),
            seconds: Value(p?.seconds ?? slot.targetSeconds),
            distanceKm: Value(p?.distanceKm),
            restSeconds: Value(slot.restSeconds),
          ));
        }
      }
      return id;
    });
  }

  /// Done, non-warm-up sets from the most recent finished workout that
  /// included [exerciseId], in set order.
  Future<List<WorkoutSet>> lastSetsFor(int exerciseId) async {
    final q = select(workoutSets).join([
      innerJoin(workouts, workouts.id.equalsExp(workoutSets.workoutId)),
    ])
      ..where(workoutSets.exerciseId.equals(exerciseId) &
          workoutSets.done.equals(true) &
          workoutSets.setType.equals('warmup').not() &
          workouts.endedAt.isNotNull())
      ..orderBy([
        OrderingTerm.desc(workouts.startedAt),
        OrderingTerm.asc(workoutSets.setIndex),
      ]);
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final latest = rows.first.readTable(workouts).id;
    return [
      for (final r in rows)
        if (r.readTable(workouts).id == latest) r.readTable(workoutSets),
    ];
  }

  Stream<List<WorkoutSet>> watchSetsOf(int workoutId) {
    return (select(workoutSets)
          ..where((t) => t.workoutId.equals(workoutId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.exerciseOrder),
            (t) => OrderingTerm.asc(t.setIndex),
          ]))
        .watch();
  }

  /// Adds an exercise at the end of a workout with [sets] sets,
  /// pre-filled from last time.
  Future<void> addExerciseToWorkout(int workoutId, int exerciseId,
      {int sets = 3, int? defaultReps, int? defaultSeconds, int rest = 90}) async {
    final maxOrder = workoutSets.exerciseOrder.max();
    final top = await (selectOnly(workoutSets)
          ..addColumns([maxOrder])
          ..where(workoutSets.workoutId.equals(workoutId)))
        .map((r) => r.read(maxOrder))
        .getSingle();
    final order = (top ?? -1) + 1;
    final prev = await lastSetsFor(exerciseId);
    for (var s = 0; s < sets; s++) {
      final p = s < prev.length ? prev[s] : (prev.isEmpty ? null : prev.last);
      await into(workoutSets).insert(WorkoutSetsCompanion.insert(
        workoutId: workoutId,
        exerciseId: exerciseId,
        exerciseOrder: order,
        setIndex: s,
        weight: Value(p?.weight),
        reps: Value(p?.reps ?? defaultReps),
        seconds: Value(p?.seconds ?? defaultSeconds),
        distanceKm: Value(p?.distanceKm),
        restSeconds: Value(rest),
      ));
    }
  }

  /// Appends a set to one exercise of a workout, copying its last set.
  Future<void> addSet(int workoutId, int exerciseOrder) async {
    final existing = await (select(workoutSets)
          ..where((t) =>
              t.workoutId.equals(workoutId) &
              t.exerciseOrder.equals(exerciseOrder))
          ..orderBy([(t) => OrderingTerm.asc(t.setIndex)]))
        .get();
    if (existing.isEmpty) return;
    final last = existing.last;
    await into(workoutSets).insert(WorkoutSetsCompanion.insert(
      workoutId: workoutId,
      exerciseId: last.exerciseId,
      exerciseOrder: exerciseOrder,
      setIndex: last.setIndex + 1,
      weight: Value(last.weight),
      reps: Value(last.reps),
      seconds: Value(last.seconds),
      distanceKm: Value(last.distanceKm),
      restSeconds: Value(last.restSeconds),
    ));
  }

  /// Inserts warm-up sets before the existing sets of one exercise.
  Future<void> addWarmupSets(int workoutId, int exerciseOrder,
      List<({double weight, int reps})> warmups) {
    return transaction(() async {
      final existing = await (select(workoutSets)
            ..where((t) =>
                t.workoutId.equals(workoutId) &
                t.exerciseOrder.equals(exerciseOrder)))
          .get();
      if (existing.isEmpty) return;
      for (final s in existing) {
        await (update(workoutSets)..where((t) => t.id.equals(s.id))).write(
            WorkoutSetsCompanion(
                setIndex: Value(s.setIndex + warmups.length)));
      }
      for (var i = 0; i < warmups.length; i++) {
        await into(workoutSets).insert(WorkoutSetsCompanion.insert(
          workoutId: workoutId,
          exerciseId: existing.first.exerciseId,
          exerciseOrder: exerciseOrder,
          setIndex: i,
          setType: const Value('warmup'),
          weight: Value(warmups[i].weight),
          reps: Value(warmups[i].reps),
          restSeconds: const Value(60),
        ));
      }
    });
  }

  Future<void> updateSet(int id, WorkoutSetsCompanion data) =>
      (update(workoutSets)..where((t) => t.id.equals(id))).write(data);

  Future<void> deleteSet(int id) =>
      (delete(workoutSets)..where((t) => t.id.equals(id))).go();

  /// Removes one exercise (all its sets) from a workout.
  Future<void> removeExerciseFromWorkout(int workoutId, int exerciseOrder) =>
      (delete(workoutSets)
            ..where((t) =>
                t.workoutId.equals(workoutId) &
                t.exerciseOrder.equals(exerciseOrder)))
          .go();

  /// Finishes a workout. Unticked sets are dropped. Returns false (and
  /// deletes the workout) if nothing was done.
  Future<bool> finishWorkout(int id) => transaction(() async {
        await (delete(workoutSets)
              ..where((t) => t.workoutId.equals(id) & t.done.equals(false)))
            .go();
        final left = await (select(workoutSets)
              ..where((t) => t.workoutId.equals(id)))
            .get();
        if (left.isEmpty) {
          await (delete(workouts)..where((t) => t.id.equals(id))).go();
          return false;
        }
        await (update(workouts)..where((t) => t.id.equals(id)))
            .write(WorkoutsCompanion(endedAt: Value(DateTime.now())));
        final enrolled = await (select(programEnrollments)
              ..where((t) => t.active.equals(true) & t.pendingWorkoutId.equals(id)))
            .get();
        for (final e in enrolled) {
          await _advanceEnrollment(e);
        }
        return true;
      });

  Future<void> discardWorkout(int id) =>
      (delete(workouts)..where((t) => t.id.equals(id))).go();

  Future<void> deleteWorkout(int id) => discardWorkout(id);

  /// Every done set of [exerciseId] in finished workouts, oldest first,
  /// paired with its workout's start time and id.
  Stream<List<(WorkoutSet, DateTime)>> watchHistoryOf(int exerciseId) {
    final q = select(workoutSets).join([
      innerJoin(workouts, workouts.id.equalsExp(workoutSets.workoutId)),
    ])
      ..where(workoutSets.exerciseId.equals(exerciseId) &
          workoutSets.done.equals(true) &
          workouts.endedAt.isNotNull())
      ..orderBy([
        OrderingTerm.asc(workouts.startedAt),
        OrderingTerm.asc(workoutSets.setIndex),
      ]);
    return q.watch().map((rows) => [
          for (final r in rows)
            (r.readTable(workoutSets), r.readTable(workouts).startedAt),
        ]);
  }

  /// Done sets in finished workouts since [from], for weekly stats.
  Stream<List<(WorkoutSet, DateTime)>> watchDoneSetsSince(DateTime from) {
    final q = select(workoutSets).join([
      innerJoin(workouts, workouts.id.equalsExp(workoutSets.workoutId)),
    ])
      ..where(workoutSets.done.equals(true) &
          workouts.endedAt.isNotNull() &
          workouts.startedAt.isBiggerOrEqualValue(from));
    return q.watch().map((rows) => [
          for (final r in rows)
            (r.readTable(workoutSets), r.readTable(workouts).startedAt),
        ]);
  }

  // ------------------------------------------------------------- Programs
  Stream<ProgramEnrollment?> watchActiveEnrollment() {
    return (select(programEnrollments)
          ..where((t) => t.active.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Starts [programKey], ending any other active program.
  Future<int> enrollInProgram(String programKey) => transaction(() async {
        await (update(programEnrollments)..where((t) => t.active.equals(true)))
            .write(const ProgramEnrollmentsCompanion(active: Value(false)));
        return into(programEnrollments).insert(
            ProgramEnrollmentsCompanion.insert(
                programKey: programKey, startedAt: DateTime.now()));
      });

  Future<void> leaveProgram(int enrollmentId) =>
      (update(programEnrollments)..where((t) => t.id.equals(enrollmentId)))
          .write(const ProgramEnrollmentsCompanion(active: Value(false)));

  /// Moves an enrollment to its next session, finishing it after the last.
  Future<void> _advanceEnrollment(ProgramEnrollment e) async {
    final p = programByKey(e.programKey);
    if (p == null) return;
    var day = e.day + 1, week = e.week;
    if (day >= p.days.length) {
      day = 0;
      week++;
    }
    final done = week >= p.weeks;
    await (update(programEnrollments)..where((t) => t.id.equals(e.id))).write(
      ProgramEnrollmentsCompanion(
        week: Value(done ? e.week : week),
        day: Value(done ? e.day : day),
        pendingWorkoutId: const Value(null),
        active: Value(!done),
        finishedAt: Value(done ? DateTime.now() : null),
      ),
    );
  }

  /// Skips the current session without logging it.
  Future<void> skipProgramSession(int enrollmentId) async {
    final e = await (select(programEnrollments)
          ..where((t) => t.id.equals(enrollmentId)))
        .getSingleOrNull();
    if (e != null) await _advanceEnrollment(e);
  }

  /// Creates the workout for the enrollment's current session.
  /// [items] are (exerciseId, prescription) in order.
  Future<int> startProgramSession(int enrollmentId, String name,
      List<(int, Prescription)> items) {
    return transaction(() async {
      final id = await into(workouts).insert(
          WorkoutsCompanion.insert(name: name, startedAt: DateTime.now()));
      for (var i = 0; i < items.length; i++) {
        final (exId, rx) = items[i];
        final prev = rx.weight == null ? await lastSetsFor(exId) : const <WorkoutSet>[];
        for (var s = 0; s < rx.sets; s++) {
          final p = s < prev.length ? prev[s] : (prev.isEmpty ? null : prev.last);
          await into(workoutSets).insert(WorkoutSetsCompanion.insert(
            workoutId: id,
            exerciseId: exId,
            exerciseOrder: i,
            setIndex: s,
            weight: Value(rx.weight ?? p?.weight),
            reps: Value(rx.reps),
            seconds: Value(rx.seconds),
            restSeconds: Value(rx.rest),
          ));
        }
      }
      await (update(programEnrollments)..where((t) => t.id.equals(enrollmentId)))
          .write(ProgramEnrollmentsCompanion(pendingWorkoutId: Value(id)));
      return id;
    });
  }

  Stream<Map<int, double>> watchOneRepMaxes() => select(oneRepMaxes)
      .watch()
      .map((rows) => {for (final r in rows) r.exerciseId: r.kg});

  Future<void> setOneRepMax(int exerciseId, double kg) =>
      into(oneRepMaxes).insertOnConflictUpdate(OneRepMaxesCompanion.insert(
          exerciseId: Value(exerciseId), kg: kg, updatedAt: DateTime.now()));

  // ----------------------------------------------------------------- Yoga
  Future<void> logYogaSession(String title, String style, int seconds) =>
      into(yogaSessions).insert(YogaSessionsCompanion.insert(
          createdAt: DateTime.now(),
          title: title,
          style: style,
          seconds: seconds));

  Stream<List<YogaSession>> watchYogaSessions({int limit = 100}) {
    return (select(yogaSessions)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Stream<List<SavedYogaFlow>> watchSavedYogaFlows() {
    return (select(savedYogaFlows)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<SavedYogaFlow?> savedYogaFlow(int id) =>
      (select(savedYogaFlows)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> saveYogaFlow(String name, String style, String stepsJson) =>
      into(savedYogaFlows).insert(SavedYogaFlowsCompanion.insert(
          name: name, style: style, steps: stepsJson, createdAt: DateTime.now()));

  Future<void> deleteSavedYogaFlow(int id) =>
      (delete(savedYogaFlows)..where((t) => t.id.equals(id))).go();
}
