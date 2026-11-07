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
