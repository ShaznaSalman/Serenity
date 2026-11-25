import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/features/routines/routine_templates.dart';
import 'package:serenity/features/yoga/yoga_builder.dart';
import 'package:serenity/features/yoga/yoga_library.dart';
import 'package:serenity/features/yoga/yoga_screens.dart' show flowToJson, flowFromSaved;

void main() {
  group('library', () {
    test('pose keys unique; focus labels known', () {
      final keys = yogaPoses.map((p) => p.key).toList();
      expect(keys.toSet().length, keys.length);
      for (final p in yogaPoses) {
        expect(p.steps, isNotEmpty, reason: p.key);
        expect(p.intensity, inInclusiveRange(1, 3), reason: p.key);
        for (final f in p.focus) {
          expect(yogaFocusLabels, contains(f), reason: '${p.key} $f');
        }
      }
    });

    test('my sessions only use known poses', () {
      for (final f in myYogaFlows) {
        for (final s in f.steps) {
          expect(yogaPoseByKey, contains(s.pose), reason: '${f.key} ${s.pose}');
          expect(s.seconds, greaterThan(0));
        }
      }
    });

    test('sun salutation: 5 rounds of 12 poses, 5 seconds each', () {
      final f = myFlowByKey('sun_salutation')!;
      expect(f.steps.length, 60);
      expect(f.steps.every((s) => s.seconds == 5), isTrue);
      expect(f.seconds, 300);
      expect(f.steps.first.note, 'Round 1 of 5');
      expect(f.steps[48].note, 'Round 5 of 5');
    });

    test('session lengths match the plan', () {
      int mins(String k) => (myFlowByKey(k)!.seconds / 60).round();
      expect(mins('main_flow'), inInclusiveRange(30, 40));
      expect(mins('face_yoga'), inInclusiveRange(5, 7));
      expect(mins('bedtime'), inInclusiveRange(10, 15));
    });

    test('sided poses in the main flow come as right/left pairs', () {
      final steps = myFlowByKey('main_flow')!.steps;
      for (var i = 0; i < steps.length; i++) {
        if (steps[i].side == 'right') {
          expect(steps[i + 1].pose, steps[i].pose);
          expect(steps[i + 1].side, 'left');
        }
      }
    });

    test('routine template links point at real yoga sessions', () {
      for (final t in routineTemplates) {
        for (final s in t.steps) {
          final link = s.link;
          if (link != null && link.startsWith('/body/yoga/flows/')) {
            expect(myFlowByKey(link.split('/').last), isNotNull, reason: link);
          }
        }
      }
    });
  });

  group('builder', () {
    test('fills exactly the requested time in every style', () {
      for (final style in yogaStyleLabels.keys) {
        for (final m in const [10, 20, 30, 45, 60]) {
          final f = buildYogaSession(minutes: m, style: style, seed: m);
          expect(f.seconds, m * 60, reason: '$style $m');
          expect(f.steps.last.pose, 'corpse', reason: '$style $m');
          expect(f.steps.first.pose, 'easy_seat');
        }
      }
    });

    test('beginner leaves out strong poses', () {
      for (var seed = 0; seed < 10; seed++) {
        final f = buildYogaSession(
            minutes: 45, style: 'hatha', beginner: true, seed: seed);
        for (final s in f.steps) {
          expect(yogaPoseByKey[s.pose]!.intensity, lessThan(3), reason: s.pose);
        }
      }
    });

    test('yin and restorative only use passive poses', () {
      for (final style in ['yin', 'restorative']) {
        final f = buildYogaSession(minutes: 45, style: style, seed: 4);
        for (final s in f.steps) {
          final p = yogaPoseByKey[s.pose]!;
          expect(p.yin || p.role == PoseRole.breath, isTrue,
              reason: '$style ${p.key}');
          expect(p.intensity, 1, reason: '$style ${p.key}');
        }
      }
    });

    test('focus is favoured', () {
      var withHips = 0, withoutHips = 0;
      for (var seed = 0; seed < 8; seed++) {
        int hips(YogaFlow f) => f.steps
            .where((s) => yogaPoseByKey[s.pose]!.focus.contains('hips'))
            .length;
        withHips += hips(buildYogaSession(
            minutes: 30, style: 'hatha', focus: {'hips'}, seed: seed));
        withoutHips +=
            hips(buildYogaSession(minutes: 30, style: 'hatha', seed: seed));
      }
      expect(withHips, greaterThan(withoutHips));
    });

    test('no pose repeats except vinyasa links and sides', () {
      final f = buildYogaSession(minutes: 60, style: 'hatha', seed: 11);
      final seen = <String>{};
      for (final s in f.steps) {
        if (s.side == 'left') continue;
        expect(seen.add(s.pose), isTrue, reason: s.pose);
      }
    });

    test('deterministic per seed', () {
      String sig(int seed) => buildYogaSession(
              minutes: 30, style: 'vinyasa', seed: seed)
          .steps
          .map((s) => s.pose)
          .join(',');
      expect(sig(3), sig(3));
    });

    test('saved JSON round-trips', () {
      final f = buildYogaSession(minutes: 20, style: 'vinyasa', seed: 1);
      final saved = SavedYogaFlow(
        id: 1,
        name: f.name,
        style: f.style,
        steps: flowToJson(f),
        createdAt: DateTime(2026),
      );
      final back = flowFromSaved(saved);
      expect(jsonEncode([for (final s in back.steps) s.toJson()]),
          flowToJson(f));
      expect(back.seconds, f.seconds);
    });
  });

  test('database logs sessions and saves flows', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.logYogaSession('Face yoga', 'face', 360);
    expect((await db.watchYogaSessions().first).single.seconds, 360);
    final id = await db.saveYogaFlow('Mine', 'yin', '[]');
    expect((await db.savedYogaFlow(id))!.name, 'Mine');
    await db.deleteSavedYogaFlow(id);
    expect(await db.watchSavedYogaFlows().first, isEmpty);
  });
}
