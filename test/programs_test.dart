import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/core/voice.dart';
import 'package:serenity/features/body/exercise_library.dart';
import 'package:serenity/features/body/program_library.dart';
import 'package:serenity/features/body/program_screens.dart' show formatPercent, describeRx;
import 'package:serenity/features/body/workout_generator.dart';

void main() {
  final libByKey = {for (final e in exerciseLibrary) e.key: e};

  group('program library', () {
    test('programs are well formed', () {
      final keys = <String>{};
      for (final p in programLibrary) {
        expect(keys.add(p.key), isTrue, reason: 'duplicate ${p.key}');
        expect(p.weeks, greaterThan(0));
        if (p.mainWeeks.isNotEmpty) {
          expect(p.mainWeeks.length, p.weeks, reason: p.key);
        }
        for (final d in p.days) {
          for (final s in d.slots) {
            expect(libByKey, contains(s.key), reason: '${p.key}: ${s.key}');
            if (s.main) {
              expect(libByKey[s.key]!.kind, 'weight_reps', reason: s.key);
            } else {
              final kind = libByKey[s.key]!.kind;
              // Accessories must give the logger something to prescribe.
              expect(
                  kind == 'time' ? s.seconds != null : s.reps != null, isTrue,
                  reason: '${p.key}: ${s.key}');
            }
          }
        }
      }
    });

    test('main-lift weights come from the training max', () {
      final p = programByKey('strength_foundations')!;
      final rx = prescribe(p, 0, 0, {'barbell_squat': 100, 'bench_press': 80});
      final squat = rx.firstWhere((r) => r.key == 'barbell_squat');
      // 100 × 0.9 × 0.70 = 63 → 62.5
      expect(squat.weight, 62.5);
      expect(squat.sets, 3);
      expect(squat.reps, 8);
      final bench = rx.firstWhere((r) => r.key == 'bench_press');
      expect(bench.weight, 50); // 80 × 0.9 × 0.7 = 50.4 → 50
      // Without a max, the % is still shown.
      final noMax = prescribe(p, 0, 1, const {});
      expect(noMax.first.weight, isNull);
      expect(noMax.first.percent, 0.70);
    });

    test('week 4 is a recovery week; last week peaks', () {
      final p = programByKey('strength_foundations')!;
      expect(p.isDeload(3), isTrue);
      expect(p.isDeload(0), isFalse);
      final peak = prescribe(p, 7, 0, {'barbell_squat': 100}).first;
      expect(peak.weight, 80); // 100 × 0.9 × 0.9 = 81 → 80
    });

    test('accessories progress by week', () {
      final p = programByKey('dumbbell_home')!;
      final w1 = prescribe(p, 0, 0, const {});
      final w5 = prescribe(p, 4, 0, const {});
      final squat1 = w1.firstWhere((r) => r.key == 'goblet_squat');
      final squat5 = w5.firstWhere((r) => r.key == 'goblet_squat');
      expect(squat1.sets, 3);
      expect(squat1.reps, 10);
      expect(squat5.sets, 4);
      expect(squat5.reps, 14);
      final plank5 = w5.firstWhere((r) => r.key == 'plank');
      expect(plank5.seconds, 45);
    });

    test('labels and formatting', () {
      final p = programByKey('bodyweight_start')!;
      expect(sessionLabel(p, 0, 1), 'Week 1 · Day B: Day B');
      expect(formatPercent(0.7), '70 %');
      expect(formatPercent(0.725), '72.5 %');
      expect(
          describeRx(const Prescription(
              key: 'x', sets: 3, reps: 8, weight: 62.5, rest: 90)),
          '3 × 8 @ 62.5 kg');
      expect(
          describeRx(const Prescription(
              key: 'x', sets: 3, reps: 8, percent: 0.75, rest: 90)),
          '3 × 8 @ 75 % TM');
      expect(spokenDuration(90), '1 minute 30 seconds');
      expect(spokenDuration(45), '45 seconds');
      expect(spokenDuration(120), '2 minutes');
    });
  });

  group('program database', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<int> exId(String key) async => (await db.exerciseByKey(key))!.id;

    Future<int> runSession(int enrollmentId, ProgramDef p, int w, int d,
        Map<String, double> maxes) async {
      final rx = prescribe(p, w, d, maxes);
      final items = [for (final r in rx) (await exId(r.key), r)];
      final wid = await db.startProgramSession(
          enrollmentId, sessionLabel(p, w, d), items);
      final first = (await db.watchSetsOf(wid).first).first;
      await db.updateSet(first.id, const WorkoutSetsCompanion(done: Value(true)));
      expect(await db.finishWorkout(wid), isTrue);
      return wid;
    }

    test('session sets carry the prescribed weight and reps', () async {
      final p = programByKey('strength_foundations')!;
      await db.setOneRepMax(await exId('barbell_squat'), 100);
      await db.setOneRepMax(await exId('barbell_squat'), 110); // upsert
      final maxes = await db.watchOneRepMaxes().first;
      expect(maxes[await exId('barbell_squat')], 110);

      final e = await db.enrollInProgram(p.key);
      final rx = prescribe(p, 0, 0, {'barbell_squat': 110});
      final wid = await db.startProgramSession(e, 'x', [
        for (final r in rx) (await exId(r.key), r),
      ]);
      final sets = await db.watchSetsOf(wid).first;
      final squatSets =
          sets.where((s) => s.exerciseOrder == 0).toList();
      expect(squatSets.length, 3);
      expect(squatSets.every((s) => s.weight == 70 && s.reps == 8), isTrue);
      expect(squatSets.first.restSeconds, 180);
      final plank = sets.where((s) => s.exerciseOrder == 3);
      expect(plank.every((s) => s.seconds == 30), isTrue);
    });

    test('finishing advances day, then week; last session completes',
        () async {
      final p = programByKey('bodyweight_start')!; // 4 weeks × 3 days
      final e = await db.enrollInProgram(p.key);
      await runSession(e, p, 0, 0, const {});
      var en = (await db.watchActiveEnrollment().first)!;
      expect((en.week, en.day), (0, 1));
      expect(en.pendingWorkoutId, isNull);

      await db.skipProgramSession(e);
      await runSession(e, p, 0, 2, const {});
      en = (await db.watchActiveEnrollment().first)!;
      expect((en.week, en.day), (1, 0));

      // Jump to the last session and finish it.
      await (db.update(db.programEnrollments)..where((t) => t.id.equals(e)))
          .write(const ProgramEnrollmentsCompanion(week: Value(3), day: Value(2)));
      await runSession(e, p, 3, 2, const {});
      expect(await db.watchActiveEnrollment().first, isNull);
    });

    test('a normal workout does not advance the program', () async {
      final p = programByKey('bodyweight_start')!;
      await db.enrollInProgram(p.key);
      final w = await db.startWorkout(name: 'Side quest');
      await db.addExerciseToWorkout(w, await exId('plank'), sets: 1);
      final s = (await db.watchSetsOf(w).first).single;
      await db.updateSet(s.id, const WorkoutSetsCompanion(done: Value(true)));
      await db.finishWorkout(w);
      final en = (await db.watchActiveEnrollment().first)!;
      expect((en.week, en.day), (0, 0));
    });

    test('enrolling in another program ends the first', () async {
      await db.enrollInProgram('bodyweight_start');
      await db.enrollInProgram('glutes_core');
      final active = await db.watchActiveEnrollment().first;
      expect(active!.programKey, 'glutes_core');
      final all = await db.select(db.programEnrollments).get();
      expect(all.where((e) => e.active).length, 1);
    });
  });

  group('generator', () {
    late AppDatabase db;
    late List<Exercise> library;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      library = await db.watchExercises().first;
    });
    tearDown(() => db.close());

    test('bodyweight only: household equipment, no stretches or machines', () {
      final plan = generateWorkout(
          library: library, equipment: {'none'}, groups: {'Full body'},
          minutes: 20, seed: 1);
      expect(plan.length, exerciseCountFor(20));
      for (final item in plan) {
        expect(householdEquipment, contains(item.exercise.equipment),
            reason: item.exercise.name);
        expect(isMainWork(item.exercise), isTrue, reason: item.exercise.name);
      }
      expect(plan.map((i) => i.exercise.id).toSet().length, plan.length);
    });

    test('same seed, same workout; different seed usually differs', () {
      List<int> ids(int seed) => [
            for (final i in generateWorkout(
                library: library, equipment: {'none', 'dumbbell'},
                groups: {'Full body'}, minutes: 30, seed: seed))
              i.exercise.id,
          ];
      expect(ids(7), ids(7));
      final variants = {for (var s = 0; s < 6; s++) ids(s).join(',')};
      expect(variants.length, greaterThan(1));
    });

    test('targets only the chosen muscles', () {
      final plan = generateWorkout(
          library: library, equipment: {'none', 'dumbbell'},
          groups: {'Core'}, minutes: 20, seed: 3);
      expect(plan, isNotEmpty);
      expect(plan.every((i) => {'abs', 'obliques'}.contains(i.exercise.primaryMuscle)),
          isTrue);
    });

    test('prescriptions match the exercise kind', () {
      final plan = generateWorkout(
          library: library, equipment: {'none', 'dumbbell', 'band'},
          groups: {'Full body'}, minutes: 45, seed: 5);
      for (final i in plan) {
        if (i.exercise.kind == 'time') {
          expect(i.seconds, isNotNull);
        } else {
          expect(i.reps, isNotNull);
        }
      }
    });

    test('swap keeps the muscle and avoids duplicates', () {
      final plan = generateWorkout(
          library: library, equipment: {'none', 'dumbbell'},
          groups: {'Legs'}, minutes: 20, seed: 2);
      final first = plan.first.exercise;
      final swap = swapFor(first, plan, library, {'none', 'dumbbell'}, 9);
      expect(swap, isNotNull);
      expect(swap!.primaryMuscle, first.primaryMuscle);
      expect(plan.map((p) => p.exercise.id), isNot(contains(swap.id)));
    });

    test('impossible combination yields an empty plan, not a crash', () {
      final plan = generateWorkout(
          library: library, equipment: {'pullup_bar'}, groups: {'Chest'},
          minutes: 20);
      expect(plan, isEmpty);
    });
  });
}
