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
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

/// Today's calendar day; changes at midnight so day-scoped streams refresh.
final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(clockProvider).value ?? DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

/// Prayer times for [day] at the saved location, or null without a location.
/// Times are returned in the phone's local time zone.
LocalPrayerTimes? computePrayerTimes(FaithSettings s, DateTime day) {
  final coords = s.coordinates;
  if (coords == null) return null;
  final pt = PrayerTimes(
    date: DateTime(day.year, day.month, day.day, 12),
    coordinates: coords,
    calculationParameters: s.calculationParameters,
  );
  return LocalPrayerTimes(
    fajr: pt.fajr.toLocal(),
    sunrise: pt.sunrise.toLocal(),
    dhuhr: pt.dhuhr.toLocal(),
    asr: pt.asr.toLocal(),
    maghrib: pt.maghrib.toLocal(),
    isha: pt.isha.toLocal(),
  );
}

final prayerTimesForDayProvider =
    Provider.family<LocalPrayerTimes?, DateTime>((ref, day) {
  return computePrayerTimes(ref.watch(faithSettingsProvider), day);
});

final todayPrayerTimesProvider = Provider<LocalPrayerTimes?>((ref) {
  return ref.watch(prayerTimesForDayProvider(ref.watch(todayProvider)));
});

class LocalPrayerTimes {
  const LocalPrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });
  final DateTime fajr, sunrise, dhuhr, asr, maghrib, isha;

  DateTime timeOf(String key) => switch (key) {
        'fajr' => fajr,
        'sunrise' => sunrise,
        'dhuhr' => dhuhr,
        'asr' => asr,
        'maghrib' => maghrib,
        _ => isha,
      };
}

/// The next prayer from now (rolls over to tomorrow's Fajr after Isha).
final nextPrayerProvider =
    Provider<({String label, DateTime time})?>((ref) {
  final now = ref.watch(clockProvider).value ?? DateTime.now();
  final today = ref.watch(todayPrayerTimesProvider);
  if (today == null) return null;
  for (final (key, label, _) in fardPrayers) {
    final t = today.timeOf(key);
    if (t.isAfter(now)) return (label: label, time: t);
  }
  final tomorrow = ref.watch(prayerTimesForDayProvider(
      ref.watch(todayProvider).add(const Duration(days: 1))));
  return tomorrow == null ? null : (label: 'Fajr', time: tomorrow.fajr);
});

/// Today's Hijri date, adjusted by the user's offset.
final hijriTodayProvider = Provider<HijriCalendar>((ref) {
  final offset = ref.watch(faithSettingsProvider).hijriOffset;
  final day = ref.watch(todayProvider).add(Duration(days: offset));
  return HijriCalendar.fromDate(day);
});

/// Salah marks for the 7 days ending today, keyed by (day, prayer).
final salahWeekProvider =
    StreamProvider<Map<(DateTime, String), String>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(databaseProvider)
      .watchSalahBetween(today.subtract(const Duration(days: 6)), today)
      .map((rows) => {for (final r in rows) (r.day, r.prayer): r.status});
});

final quranSecondsTodayProvider = StreamProvider<int>((ref) {
  return ref
      .watch(databaseProvider)
      .watchQuranSecondsOn(ref.watch(todayProvider));
});

final dhikrTodayProvider = StreamProvider<int>((ref) {
  return ref
      .watch(databaseProvider)
      .watchDhikrCountOn(ref.watch(todayProvider));
});

final fastsProvider = StreamProvider<List<FastLog>>((ref) {
  return ref.watch(databaseProvider).watchFasts();
});

final bookmarksProvider = StreamProvider<List<QuranBookmark>>((ref) {
  return ref.watch(databaseProvider).watchBookmarks();
});

final customDuasProvider = StreamProvider<List<CustomDua>>((ref) {
  return ref.watch(databaseProvider).watchCustomDuas();
});

/// Asks for location permission and returns an approximate position.
/// Throws a [LocationException] with a user-facing message on failure.
Future<Position> getApproximatePosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException(
        'Location is turned off. Turn it on, or enter coordinates manually.');
  }
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) {
    perm = await Geolocator.requestPermission();
  }
  if (perm == LocationPermission.denied ||
      perm == LocationPermission.deniedForever) {
    throw const LocationException(
        'Location permission was denied. You can enter coordinates manually.');
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low,
      timeLimit: Duration(seconds: 20),
    ),
  );
}

class LocationException implements Exception {
  const LocationException(this.message);
  final String message;
  @override
  String toString() => message;
}

String formatCountdown(Duration d) {
  if (d.isNegative) return '0m';
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m ${s.toString().padLeft(2, '0')}s';
  return '${s}s';
}
