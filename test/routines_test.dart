import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/features/faith/faith_providers.dart';
import 'package:serenity/features/faith/faith_settings.dart';
import 'package:serenity/features/routines/routine_alerts.dart';
import 'package:serenity/features/routines/routine_logic.dart';
import 'package:serenity/features/routines/routine_templates.dart';

void main() {
  final day = DateTime(2026, 12, 1); // a Tuesday
  final prayers = LocalPrayerTimes(
    fajr: DateTime(2026, 12, 1, 4, 52),
    sunrise: DateTime(2026, 12, 1, 6, 6),
    dhuhr: DateTime(2026, 12, 1, 12, 0),
    asr: DateTime(2026, 12, 1, 15, 21),
    maghrib: DateTime(2026, 12, 1, 17, 52),
    isha: DateTime(2026, 12, 1, 19, 2),
  );

  Routine routine(int id,
          {int days = 127, int? time, String? anchor, bool remind = false}) =>
      Routine(
        id: id,
        name: 'R$id',
        colorValue: 0,
        days: days,
        timeOfDay: time,
        anchor: anchor,
        offsetMinutes: 0,
        remind: remind,
        sortOrder: id,
        createdAt: day,
        archived: false,
      );

  RoutineStep step(int id, int routineId,
          {int? time, String? anchor, int offset = 0, bool remind = false}) =>
      RoutineStep(
        id: id,
        routineId: routineId,
        position: id,
        title: 'S$id',
        timeOfDay: time,
        anchor: anchor,
        offsetMinutes: offset,
        remind: remind,
      );

  group('times', () {
    test('anchor wins when prayer times known, else fixed fallback', () {
      expect(
          effectiveMinutes(
              timeOfDay: 4 * 60 + 45,
              anchor: 'fajr',
              offsetMinutes: -5,
              prayers: prayers),
          4 * 60 + 47);
      expect(
          effectiveMinutes(
              timeOfDay: 4 * 60 + 45, anchor: 'fajr', offsetMinutes: -5),
          4 * 60 + 45);
      expect(effectiveMinutes(anchor: 'fajr'), isNull);
      expect(effectiveMinutes(timeOfDay: 600), 600);
    });

    test('offset is clamped inside the day', () {
      expect(
          effectiveMinutes(anchor: 'isha', offsetMinutes: 5000, prayers: prayers),
          24 * 60 - 1);
    });

    test('formatting', () {
      expect(formatMinutes(0), '12:00 AM');
      expect(formatMinutes(4 * 60 + 5), '4:05 AM');
      expect(formatMinutes(12 * 60), '12:00 PM');
      expect(formatMinutes(22 * 60 + 30), '10:30 PM');
      expect(anchorText('fajr', -5), 'Fajr − 5 min');
      expect(anchorText('asr', 0), 'Asr');
    });

    test('weekday mask', () {
      expect(runsOn(127, day), isTrue);
      expect(runsOn(1 << 1, day), isTrue); // Tuesday
      expect(runsOn(1 << 0, day), isFalse); // Monday only
    });
  });

  group('timeline', () {
    test('timed steps sorted; scheduled routine is one entry; '
        'untimed steps and off-days skipped', () {
      final items = buildTimeline(
        routines: [
          routine(1),
          routine(2, time: 6 * 60),
          routine(3, days: 1, time: 5 * 60), // Monday only
        ],
        steps: [
          step(10, 1, time: 20 * 60),
          step(11, 1, anchor: 'fajr'),
          step(12, 1), // untimed
          step(20, 2, time: 23 * 60), // ignored: routine has its own time
          step(21, 2),
        ],
        day: day,
        prayers: prayers,
      );
      expect([for (final i in items) i.title], ['S11', 'R2', 'S10']);
      expect(items[1].isRoutine, isTrue);
      expect(items[1].routineSteps.length, 2);
    });

    test('current index is the last started item', () {
      final items = buildTimeline(
        routines: [routine(1)],
        steps: [
          step(1, 1, time: 300),
          step(2, 1, time: 600),
          step(3, 1, time: 900),
        ],
        day: day,
      );
      expect(currentIndex(items, DateTime(2026, 12, 1, 4)), -1);
      expect(currentIndex(items, DateTime(2026, 12, 1, 10)), 1);
      expect(currentIndex(items, DateTime(2026, 12, 1, 23)), 2);
    });
  });

  group('streak', () {
    test('a day counts only when every step was done', () {
      final r = routine(1);
      final steps = [step(1, 1), step(2, 1)];
      StepCompletion c(int stepId, int daysAgo) => StepCompletion(
            id: stepId * 100 + daysAgo,
            stepId: stepId,
            day: day.subtract(Duration(days: daysAgo)),
            doneAt: day,
          );
      final completions = [
        c(1, 0), c(2, 0), // today: full
        c(1, 1), c(2, 1), // yesterday: full
        c(1, 2), // two days ago: partial -> breaks
        c(1, 3), c(2, 3),
      ];
      expect(
          routineStreak(
              routine: r, steps: steps, completions: completions, now: day),
          2);
    });
  });

  group('reminder planning', () {
    const colombo = FaithSettings(latitude: 6.9271, longitude: 79.8612);

    test('only reminded items, only future, unique ids, routed', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      final plan = planRoutineAlerts(
        routines: [routine(1), routine(2, time: 21 * 60, remind: true)],
        steps: [
          step(1, 1, time: 8 * 60, remind: true), // past today
          step(2, 1, time: 18 * 60, remind: true),
          step(3, 1, time: 19 * 60), // not reminded
          step(4, 1, anchor: 'asr', remind: true),
        ],
        faith: colombo,
        now: now,
      );
      // Today: S4 (asr), S2, R2. Next two days: S1, S4, S2, R2 each.
      expect(plan.length, 3 + 4 * 2);
      expect(plan.every((n) => n.at.isAfter(now)), isTrue);
      expect(plan.map((n) => n.id).toSet().length, plan.length);
      expect(plan.every((n) => n.id >= 20000 && n.id < 22000), isTrue);
      final r2 = plan.firstWhere((n) => n.title == 'Time for R2');
      expect(r2.route, '/routines/2/play');
      expect(plan.firstWhere((n) => n.title == 'S2').route, '/plan');
    });
  });

  group('database', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('templates install with steps in order', () async {
      for (final t in routineTemplates) {
        final id = await installTemplate(db, t);
        final steps = await db.watchStepsOf(id).first;
        expect(steps.length, t.steps.length, reason: t.name);
        expect([for (final s in steps) s.title],
            [for (final s in t.steps) s.title]);
        expect([for (final s in steps) s.position],
            List.generate(steps.length, (i) => i));
      }
      expect((await db.watchRoutines().first).length, routineTemplates.length);
    });

    test('early riser template is timed and anchors the fard prayers', () {
      final t = routineTemplates.firstWhere((t) => t.id == 'early_riser');
      expect(t.isDayPlan, isTrue);
      final anchored = {for (final s in t.steps) if (s.anchor != null) s.title};
      expect(anchored, containsAll(['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']));
      // Every step has a fallback clock time.
      expect(t.steps.every((s) => s.minutes != null), isTrue);
    });

    test('done marks, reorder, add, delete cascades', () async {
      final id = await db.createRoutine(
        RoutinesCompanion.insert(
            name: 'Test', colorValue: 0, createdAt: DateTime.now()),
        [
          for (final title in ['a', 'b', 'c'])
            RoutineStepsCompanion.insert(
                routineId: 0, position: 0, title: title),
        ],
      );
      var steps = await db.watchStepsOf(id).first;
      await db.setStepDone(steps[0].id, day, true);
      await db.setStepDone(steps[0].id, day, true); // idempotent
      expect(await db.watchDoneStepIds(day).first, {steps[0].id});

      await db.reorderSteps([steps[2].id, steps[0].id, steps[1].id]);
      steps = await db.watchStepsOf(id).first;
      expect([for (final s in steps) s.title], ['c', 'a', 'b']);

      await db.addStep(
          id, const RoutineStepsCompanion(title: Value('d')));
      steps = await db.watchStepsOf(id).first;
      expect(steps.last.title, 'd');
      expect(steps.last.position, 3);

      await db.deleteRoutine(id);
      expect(await db.watchStepsOf(id).first, isEmpty);
      expect(await db.watchDoneStepIds(day).first, isEmpty);
    });
  });

  test('upgrade from v2 adds routine tables and keeps data', () async {
    final dir = await Directory.systemTemp.createTemp('serenity_v2');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await db.cycleSalah(day, 'fajr');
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
      'step_completions',
      'routine_steps',
      'routines',
    ]) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 2');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.watchSalahBetween(day, day).first).length, 1);
    final id = await installTemplate(db, routineTemplates.first);
    expect(await db.watchStepsOf(id).first, isNotEmpty);
  });
}
