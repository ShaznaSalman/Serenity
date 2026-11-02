import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/features/faith/faith_providers.dart';
import 'package:serenity/features/faith/faith_settings.dart';
import 'package:serenity/features/faith/prayer_alerts.dart';

void main() {
  const colombo = FaithSettings(latitude: 6.9271, longitude: 79.8612);
  final morning = DateTime(2026, 12, 1, 8); // after Fajr, before Dhuhr

  test('nothing planned without location or enabled prayers', () {
    expect(
        planPrayerAlerts(
            faith: const FaithSettings(),
            alerts: const PrayerAlertSettings(enabled: {'fajr'}),
            now: morning),
        isEmpty);
    expect(
        planPrayerAlerts(
            faith: colombo,
            alerts: const PrayerAlertSettings(),
            now: morning),
        isEmpty);
  });

  test('all five prayers over 14 days, skipping ones already past', () {
    final plan = planPrayerAlerts(
      faith: colombo,
      alerts: const PrayerAlertSettings(
          enabled: {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}),
      now: morning,
    );
    // Today's Fajr has passed: 14 * 5 - 1.
    expect(plan.length, 69);
    expect(plan.first.prayerLabel, 'Dhuhr');
    expect(plan.every((a) => a.at.isAfter(morning)), isTrue);
    // Ids are unique so one reminder never overwrites another.
    expect(plan.map((a) => a.id).toSet().length, plan.length);
    // In order.
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].at.isAfter(plan[i - 1].at), isTrue);
    }
  });

  test('minutes-before shifts the reminder, not the prayer time', () {
    final plan = planPrayerAlerts(
      faith: colombo,
      alerts: const PrayerAlertSettings(enabled: {'asr'}, minutesBefore: 10),
      now: morning,
    );
    final asr = computePrayerTimes(colombo, morning)!.asr;
    expect(plan.first.prayerTime, asr);
    expect(plan.first.at, asr.subtract(const Duration(minutes: 10)));
    expect(plan.length, 14);
  });

  test('a reminder whose early time has passed is skipped', () {
    final asr = computePrayerTimes(colombo, morning)!.asr;
    final plan = planPrayerAlerts(
      faith: colombo,
      alerts: const PrayerAlertSettings(enabled: {'asr'}, minutesBefore: 15),
      now: asr.subtract(const Duration(minutes: 5)),
    );
    expect(plan.first.prayerTime.day, isNot(asr.day));
    expect(plan.length, 13);
  });

  test('ids stay inside the prayer-reminder range', () {
    final plan = planPrayerAlerts(
      faith: colombo,
      alerts: const PrayerAlertSettings(
          enabled: {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}),
      now: DateTime(2026, 12, 1),
    );
    expect(plan.every((a) => a.id >= 10000 && a.id < 11000), isTrue);
    expect(fardPrayers.length, 5);
  });
}
