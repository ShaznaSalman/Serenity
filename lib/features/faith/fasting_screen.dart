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
  if (m == 10 && d == 1) return (text: 'Eid al-Fitr: no fasting today', forbidden: true);
  if (m == 12 && d == 10) return (text: 'Eid al-Adha: no fasting today', forbidden: true);
  if (m == 12 && d >= 11 && d <= 13) {
    return (text: 'Days of Tashreeq: no fasting today', forbidden: true);
  }
  if (m == 9) return (text: 'Ramadan, day $d', forbidden: false);
  if (m == 12 && d == 9) return (text: 'Day of Arafah', forbidden: false);
  if (m == 1 && (d == 9 || d == 10)) return (text: 'Tasu‘a / Ashura', forbidden: false);
  if (d >= 13 && d <= 15) return (text: 'White days (13–15)', forbidden: false);
  if (m == 10) return (text: 'Six days of Shawwal', forbidden: false);
  if (day.weekday == DateTime.monday) return (text: 'Monday sunnah fast', forbidden: false);
  if (day.weekday == DateTime.thursday) {
    return (text: 'Thursday sunnah fast', forbidden: false);
  }
  return null;
}

class FastingScreen extends ConsumerWidget {
  const FastingScreen({super.key});

