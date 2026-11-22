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
