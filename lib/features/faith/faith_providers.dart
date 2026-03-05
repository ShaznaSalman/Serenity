import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'faith_settings.dart';

/// The five obligatory prayers, in order, with their persisted keys.
const fardPrayers = <(String key, String label, Prayer prayer)>[
  ('fajr', 'Fajr', Prayer.fajr),
  ('dhuhr', 'Dhuhr', Prayer.dhuhr),
  ('asr', 'Asr', Prayer.asr),
  ('maghrib', 'Maghrib', Prayer.maghrib),
  ('isha', 'Isha', Prayer.isha),
];

/// Emits the current time once a second (drives countdowns).
final clockProvider = StreamProvider<DateTime>((ref) {
