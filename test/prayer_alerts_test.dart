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
