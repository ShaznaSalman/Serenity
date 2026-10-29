import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/features/faith/fasting_screen.dart';
import 'package:serenity/features/faith/quran/quran_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Quran data', () {
    late QuranData q;
    setUpAll(() async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      q = await c.read(quranDataProvider.future);
    });

    test('114 surahs, 6236 ayahs, 30 juz', () {
      expect(q.surahs.length, 114);
      final total = q.surahs.fold<int>(0, (n, s) => n + s.ayahCount);
      expect(total, 6236);
      expect(q.juzStarts.length, 30);
    });

    test('every ayah has Arabic and English text', () {
      for (final s in q.surahs) {
        for (final a in q.ayahsOf(s.number)) {
          expect(a.arabic, isNotEmpty, reason: '${a.surah}:${a.number} ar');
          expect(a.english, isNotEmpty, reason: '${a.surah}:${a.number} en');
        }
      }
    });

    test('basmala is split off ayah 1 for display, except 1 and 9', () {
      expect(q.displayText(q.ayah(1, 1)).hasBasmala, isFalse);
      expect(q.displayText(q.ayah(9, 1)).hasBasmala, isFalse);
      final baqarah = q.displayText(q.ayah(2, 1));
      expect(baqarah.hasBasmala, isTrue);
      expect(baqarah.text.startsWith(q.basmala), isFalse);
      expect(baqarah.text, isNotEmpty);
      // Underlying text is untouched.
      expect(q.ayah(2, 1).arabic.startsWith(q.basmala), isTrue);
    });

    test('juz lookup', () {
      expect(q.juzOf(1, 1), 1);
      expect(q.juzOf(2, 141), 1);
      expect(q.juzOf(2, 142), 2);
      expect(q.juzOf(114, 6), 30);
    });
  });

  group('Faith database', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('salah cycles none -> prayed -> late -> none', () async {
      final day = DateTime(2026, 11, 30, 15, 20);
      Future<String?> status() async {
        final rows = await db
            .watchSalahBetween(day, day)
            .first;
        return rows.where((r) => r.prayer == 'asr').firstOrNull?.status;
      }

      expect(await status(), isNull);
      await db.cycleSalah(day, 'asr');
      expect(await status(), 'prayed');
      await db.cycleSalah(day, 'asr');
      expect(await status(), 'late');
      await db.cycleSalah(day, 'asr');
      expect(await status(), isNull);
    });

    test('bookmark toggles', () async {
      expect(await db.toggleBookmark(2, 255), isTrue);
      expect((await db.watchBookmarks().first).length, 1);
      expect(await db.toggleBookmark(2, 255), isFalse);
      expect(await db.watchBookmarks().first, isEmpty);
    });

    test('quran seconds and dhikr sum per day', () async {
      await db.addQuranSession(120, 1);
      await db.addQuranSession(60, 2);
      await db.addDhikr('SubhanAllah', 33);
      await db.addDhikr('Alhamdulillah', 33);
      expect(await db.watchQuranSecondsOn(DateTime.now()).first, 180);
      expect(await db.watchDhikrCountOn(DateTime.now()).first, 66);
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(await db.watchQuranSecondsOn(yesterday).first, 0);
    });

    test('one fast per day; null clears', () async {
      final day = DateTime(2026, 11, 30, 9);
      await db.setFast(day, 'sunnah');
      await db.setFast(day, 'qada');
      var fasts = await db.watchFasts().first;
      expect(fasts.single.kind, 'qada');
      await db.setFast(day, null);
      fasts = await db.watchFasts().first;
      expect(fasts, isEmpty);
    });
  });

  test('upgrade from v1 keeps existing data and adds new tables', () async {
    final dir = await Directory.systemTemp.createTemp('serenity_mig');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    // Build a v1 database: full schema, then strip the v2 tables.
    var db = AppDatabase(NativeDatabase(file));
    await db.insertMood(
        MoodsCompanion.insert(createdAt: DateTime.now(), score: 4));
    for (final t in [
      'salah_logs',
      'quran_bookmarks',
      'quran_sessions',
      'dhikr_logs',
      'fast_logs',
      'custom_duas',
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
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.watchRecentMoods().first).single.score, 4);
    await db.cycleSalah(DateTime.now(), 'fajr');
    await db.setFast(DateTime.now(), 'nafl');
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.read<int>('user_version'), 6);
  });

  group('fastingNote', () {
    HijriCalendar h(int y, int m, int d) => HijriCalendar()
      ..hYear = y
      ..hMonth = m
      ..hDay = d;
    final wednesday = DateTime(2026, 12, 2);

    test('Eid days are forbidden', () {
      expect(fastingNote(wednesday, h(1448, 10, 1))!.forbidden, isTrue);
      expect(fastingNote(wednesday, h(1448, 12, 10))!.forbidden, isTrue);
      expect(fastingNote(wednesday, h(1448, 12, 12))!.forbidden, isTrue);
    });

    test('Arafah, Ashura, white days, Ramadan', () {
      expect(fastingNote(wednesday, h(1448, 12, 9))!.text, contains('Arafah'));
      expect(fastingNote(wednesday, h(1448, 1, 10))!.text, contains('Ashura'));
      expect(fastingNote(wednesday, h(1448, 5, 14))!.text, contains('White'));
      expect(fastingNote(wednesday, h(1448, 9, 3))!.text, 'Ramadan, day 3');
    });

    test('Monday/Thursday, ordinary Wednesday', () {
      expect(fastingNote(DateTime(2026, 11, 30), h(1448, 5, 2))!.text,
          contains('Monday'));
      expect(fastingNote(DateTime(2026, 12, 3), h(1448, 5, 5))!.text,
          contains('Thursday'));
      expect(fastingNote(wednesday, h(1448, 5, 4)), isNull);
    });
  });
}
