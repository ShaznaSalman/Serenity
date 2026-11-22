import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/features/body/exercise_library.dart';
import 'package:serenity/features/body/workout_logic.dart';
import 'package:serenity/features/body/workout_templates.dart';

WorkoutSet _set({
  double? weight,
  int? reps,
  int? seconds,
  bool done = true,
  String type = 'normal',
}) =>
    WorkoutSet(
      id: 1,
      workoutId: 1,
      exerciseId: 1,
      exerciseOrder: 0,
      setIndex: 0,
      setType: type,
      weight: weight,
      reps: reps,
      seconds: seconds,
      done: done,
    );

void main() {
  group('library', () {
    test('keys unique, labels known, instructions present', () {
      final keys = exerciseLibrary.map((e) => e.key).toList();
      expect(keys.toSet().length, keys.length);
      for (final e in exerciseLibrary) {
        expect(muscleLabels, contains(e.primary), reason: e.key);
        for (final m in e.secondary) {
          expect(muscleLabels, contains(m), reason: '${e.key} $m');
        }
        expect(equipmentLabels, contains(e.equipment), reason: e.key);
        expect(kindLabels, contains(e.kind), reason: e.key);
        expect(e.steps, isNotEmpty, reason: e.key);
      }
    });

    test('every starter plan uses library exercises', () {
      final keys = exerciseLibrary.map((e) => e.key).toSet();
      for (final p in starterPlans) {
        for (final s in p.slots) {
          expect(keys, contains(s.key), reason: '${p.name}: ${s.key}');
        }
      }
    });
  });

  group('maths', () {
    test('estimated 1RM', () {
      expect(estimateOneRepMax(100, 1), 100);
      expect(estimateOneRepMax(100, 10), closeTo(133.33, 0.01));
      expect(estimateOneRepMax(100, 20), isNull); // too many reps
      expect(estimateOneRepMax(null, 5), isNull);
      expect(estimateOneRepMax(0, 5), isNull);
    });

    test('personal bests ignore warm-ups and unticked sets', () {
      final b = PersonalBests.of([
        _set(weight: 60, reps: 8),
        _set(weight: 70, reps: 5),
        _set(weight: 100, reps: 1, type: 'warmup'),
        _set(weight: 90, reps: 3, done: false),
      ]);
      expect(b.weight, 70);
      expect(b.volume, 480); // 60 × 8
      expect(b.reps, 8);
      expect(b.oneRepMax, closeTo(81.67, 0.01)); // 70 × (1 + 5/30)
    });

    test('records beaten', () {
      const before = PersonalBests(weight: 70, oneRepMax: 80, volume: 480, reps: 8);
      expect(recordsBeaten(_set(weight: 72.5, reps: 5), before, 'weight_reps'),
          containsAll([PrKind.weight, PrKind.oneRepMax]));
      expect(recordsBeaten(_set(weight: 50, reps: 10), before, 'weight_reps'),
          {PrKind.volume});
      expect(recordsBeaten(_set(weight: 50, reps: 5), before, 'weight_reps'),
          isEmpty);
      // No history yet: a first set is not a "record".
      expect(recordsBeaten(_set(weight: 50, reps: 5), const PersonalBests(),
          'weight_reps'), isEmpty);
      expect(recordsBeaten(_set(reps: 9), before, 'reps'), {PrKind.reps});
      expect(
          recordsBeaten(_set(seconds: 45), const PersonalBests(seconds: 30), 'time'),
          {PrKind.time});
      expect(
          recordsBeaten(_set(weight: 200, reps: 1, type: 'warmup'), before,
              'weight_reps'),
          isEmpty);
    });

    test('warm-up ramp', () {
      final ramp = warmupSets(100);
      expect([for (final r in ramp) r.weight], [20, 50, 70, 85]);
      expect([for (final r in ramp) r.reps], [10, 5, 3, 1]);
      expect(warmupSets(20), isEmpty);
      // Light working weight: no duplicate or above-working steps.
      final light = warmupSets(30);
      expect(light.every((r) => r.weight < 30), isTrue);
      expect(light.map((r) => r.weight).toSet().length, light.length);
    });

    test('plates', () {
      expect(platesFor(100).perSide, [25, 15]);
      expect(platesFor(60).perSide, [20]);
      expect(platesFor(20).perSide, isEmpty);
      final odd = platesFor(61);
      expect(odd.perSide, [20]);
      expect(odd.remainder, closeTo(1, 1e-9));
      expect(platesFor(102.5).perSide, [25, 15, 1.25]);
    });

    test('formatting', () {
      expect(formatWeight(60), '60');
      expect(formatWeight(62.5), '62.5');
      expect(formatWeight(1.25), '1.25');
      expect(formatSeconds(45), '45s');
      expect(formatSeconds(90), '1m 30s');
      expect(describeSet(_set(weight: 60, reps: 8), 'weight_reps'), '60 kg × 8');
      expect(describeSet(_set(seconds: 30), 'time'), '30s');
    });
  });

  group('database', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('built-ins are seeded on open and re-sync is idempotent', () async {
      final list = await db.watchExercises().first;
      expect(list.length, exerciseLibrary.length);
      await db.syncBuiltinExercises();
      expect((await db.watchExercises().first).length, exerciseLibrary.length);
    });

    test('starter plans install; workout pre-fills from the plan', () async {
      for (final p in starterPlans) {
        await installPlan(db, p);
      }
      final plans = await db.watchWorkoutTemplates().first;
      expect(plans.length, starterPlans.length);

      final core = plans.firstWhere((p) => p.name == 'Core');
      final id = await db.startWorkout(name: 'Core', templateId: core.id);
      final sets = await db.watchSetsOf(id).first;
      final expected = starterPlans
          .firstWhere((p) => p.name == 'Core')
          .slots
          .fold<int>(0, (n, s) => n + s.sets);
      expect(sets.length, expected);
      expect(sets.first.reps, 15); // crunches 3 × 15
      final plank = await db.exerciseByKey('plank');
      expect(sets.firstWhere((s) => s.exerciseId == plank!.id).seconds, 30);
    });

    test('finish drops unticked sets; empty workout is discarded', () async {
      final squat = (await db.exerciseByKey('barbell_squat'))!;
      final id = await db.startWorkout(name: 'Legs');
      await db.addExerciseToWorkout(id, squat.id, sets: 3);
      var sets = await db.watchSetsOf(id).first;
      await db.updateSet(
          sets[0].id,
          const WorkoutSetsCompanion(
              weight: Value(60), reps: Value(5), done: Value(true)));
      expect(await db.finishWorkout(id), isTrue);
      sets = await db.watchSetsOf(id).first;
      expect(sets.length, 1);
      expect(await db.watchActiveWorkout().first, isNull);

      final empty = await db.startWorkout(name: 'Nothing');
      expect(await db.finishWorkout(empty), isFalse);
      expect(await db.watchWorkout(empty).first, isNull);
    });

    test('next workout pre-fills from last time', () async {
      final bench = (await db.exerciseByKey('bench_press'))!;
      final first = await db.startWorkout(name: 'A');
      await db.addExerciseToWorkout(first, bench.id, sets: 2);
      for (final (i, s) in (await db.watchSetsOf(first).first).indexed) {
        await db.updateSet(
            s.id,
            WorkoutSetsCompanion(
                weight: Value(50.0 + i * 5), reps: const Value(8), done: const Value(true)));
      }
      await db.finishWorkout(first);

      final second = await db.startWorkout(name: 'B');
      await db.addExerciseToWorkout(second, bench.id, sets: 3);
      final sets = await db.watchSetsOf(second).first;
      expect([for (final s in sets) s.weight], [50, 55, 55]);
      expect(sets.every((s) => !s.done), isTrue);
    });

    test('warm-up sets go first; add set copies the last one', () async {
      final dl = (await db.exerciseByKey('deadlift'))!;
      final id = await db.startWorkout(name: 'Pull');
      await db.addExerciseToWorkout(id, dl.id, sets: 1);
      final work = (await db.watchSetsOf(id).first).single;
      await db.updateSet(work.id,
          const WorkoutSetsCompanion(weight: Value(100), reps: Value(5)));
      await db.addWarmupSets(id, 0, warmupSets(100));
      await db.addSet(id, 0);
      final sets = await db.watchSetsOf(id).first;
      expect([for (final s in sets) s.setType],
          ['warmup', 'warmup', 'warmup', 'warmup', 'normal', 'normal']);
      expect(sets.last.weight, 100);
      expect([for (final s in sets) s.setIndex], [0, 1, 2, 3, 4, 5]);
    });

    test('deleting a plan keeps past workouts', () async {
      final planId = await installPlan(db, starterPlans[2]);
      final w = await db.startWorkout(name: 'Core', templateId: planId);
      final s = (await db.watchSetsOf(w).first).first;
      await db.updateSet(s.id, const WorkoutSetsCompanion(done: Value(true)));
      await db.finishWorkout(w);
      await db.deleteWorkoutTemplate(planId);
      final kept = await db.watchWorkout(w).first;
      expect(kept, isNotNull);
      expect(kept!.templateId, isNull);
    });
  });

  test('upgrade from v3 adds workout tables, keeps routines', () async {
    final dir = await Directory.systemTemp.createTemp('serenity_v3');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.createRoutine(
        RoutinesCompanion.insert(
            name: 'Keep me', colorValue: 0, createdAt: DateTime.now()),
        const []);
    for (final t in [
      'saved_yoga_flows',
      'yoga_sessions',
      'one_rep_maxes',
      'program_enrollments',
      'workout_sets',
      'workouts',
      'template_exercises',
      'workout_templates',
      'exercises',
    ]) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.watchRoutines().first).single.name, 'Keep me');
    expect((await db.watchExercises().first).length, exerciseLibrary.length);
  });
}
