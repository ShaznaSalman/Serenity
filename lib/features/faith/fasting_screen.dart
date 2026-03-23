import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../../core/database/database_provider.dart';
import 'faith_providers.dart';
import 'faith_settings.dart';

const fastKinds = {
  'ramadan': 'Ramadan',
  'sunnah': 'Sunnah',
  'qada': 'Making up (qada)',
  'nafl': 'Voluntary',
};

/// A short note about [day] for fasting, or null for an ordinary day.
/// [h] is the (offset-adjusted) Hijri date of that day.
({String text, bool forbidden})? fastingNote(DateTime day, HijriCalendar h) {
  final m = h.hMonth, d = h.hDay;
