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
