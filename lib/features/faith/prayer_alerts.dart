import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/app_providers.dart';
import '../../core/database/app_database.dart' show dayOf;
import 'faith_providers.dart';
import 'faith_settings.dart';

/// How far ahead reminders are scheduled. They are re-planned every time the
/// app opens, so this only matters if the app goes unopened for a while.
const alertDays = 14;

/// Notification ids for prayer reminders live in [_idBase, _idBase + 1000).
const _idBase = 10000;

const _channelId = 'prayer_times';
const _channelName = 'Prayer times';

/// Which prayers to be reminded of, and how early.
class PrayerAlertSettings {
  const PrayerAlertSettings({
    this.enabled = const {},
    this.minutesBefore = 0,
  });

  /// Keys from [fardPrayers] (`fajr`, `dhuhr`, ...).
  final Set<String> enabled;
  final int minutesBefore;

  bool get anyEnabled => enabled.isNotEmpty;
}

class PrayerAlertSettingsNotifier extends Notifier<PrayerAlertSettings> {
  static const _kEnabled = 'faith.alerts.enabled';
  static const _kBefore = 'faith.alerts.minutesBefore';

  @override
  PrayerAlertSettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return PrayerAlertSettings(
      enabled: (prefs.getStringList(_kEnabled) ?? const []).toSet(),
      minutesBefore: prefs.getInt(_kBefore) ?? 0,
    );
  }

  Future<void> setEnabled(Set<String> keys) async {
    state = PrayerAlertSettings(
        enabled: keys, minutesBefore: state.minutesBefore);
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_kEnabled, keys.toList());
  }

  Future<void> setMinutesBefore(int m) async {
    state = PrayerAlertSettings(enabled: state.enabled, minutesBefore: m);
    await ref.read(sharedPreferencesProvider).setInt(_kBefore, m);
  }
}

final prayerAlertSettingsProvider =
    NotifierProvider<PrayerAlertSettingsNotifier, PrayerAlertSettings>(
        PrayerAlertSettingsNotifier.new);

/// One reminder to schedule.
class PlannedAlert {
  const PlannedAlert(this.id, this.at, this.prayerLabel, this.prayerTime);
  final int id;
  final DateTime at;
  final String prayerLabel;
  final DateTime prayerTime;
}

/// Pure planning step: which reminders should exist from [now] onward.
/// Kept separate from the plugin so it can be unit tested.
List<PlannedAlert> planPrayerAlerts({
  required FaithSettings faith,
  required PrayerAlertSettings alerts,
  required DateTime now,
  int days = alertDays,
}) {
  if (!faith.hasLocation || !alerts.anyEnabled) return const [];
  final out = <PlannedAlert>[];
  final start = dayOf(now);
  for (var d = 0; d < days; d++) {
    final day = start.add(Duration(days: d));
    final times = computePrayerTimes(faith, day);
    if (times == null) continue;
    for (var i = 0; i < fardPrayers.length; i++) {
      final (key, label, _) = fardPrayers[i];
      if (!alerts.enabled.contains(key)) continue;
      final prayerTime = times.timeOf(key);
      final at = prayerTime.subtract(Duration(minutes: alerts.minutesBefore));
      if (!at.isAfter(now)) continue;
      out.add(PlannedAlert(_idBase + d * 10 + i, at, label, prayerTime));
    }
  }
  return out;
}

/// Wraps the notifications plugin for prayer reminders.
class PrayerAlertService {
  PrayerAlertService._();
  static final instance = PrayerAlertService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Called with the notification's payload (an in-app route) when the user
  /// taps a reminder. Set by the app to navigate.
  void Function(String? route)? onOpen;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_serenity'),
      ),
      onDidReceiveNotificationResponse: (r) => onOpen?.call(r.payload),
    );
    await _android?.createNotificationChannel(const AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'A reminder when each prayer time begins',
      importance: Importance.high,
    ));
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final route = launch!.notificationResponse?.payload;
      // Let the router finish building before navigating.
      Future.delayed(
          const Duration(milliseconds: 300), () => onOpen?.call(route));
    }
  }

  /// Asks for notification permission (Android 13+). Returns whether granted.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  Future<bool> canScheduleExact() async =>
      kIsWeb || (await _android?.canScheduleExactNotifications() ?? true);

  /// Opens the system screen where the user can allow exact alarms.
  Future<void> requestExact() async {
    await _android?.requestExactAlarmsPermission();
  }

  /// Replaces all scheduled prayer reminders with [planned].
  Future<void> apply(List<PlannedAlert> planned) async {
    if (kIsWeb) return; // browsers can't schedule while closed
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (p.id >= _idBase && p.id < _idBase + 1000) {
        await _plugin.cancel(id: p.id);
      }
    }
    if (planned.isEmpty) return;
    final mode = await canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
    );
    for (final a in planned) {
      final early = a.at.isBefore(a.prayerTime);
      await _plugin.zonedSchedule(
        id: a.id,
        // Absolute instant; UTC avoids needing the device's zone name.
        scheduledDate: tz.TZDateTime.from(a.at.toUtc(), tz.UTC),
        notificationDetails: details,
        androidScheduleMode: mode,
        title: early
            ? '${a.prayerLabel} at ${DateFormat.jm().format(a.prayerTime)}'
            : 'Time for ${a.prayerLabel}',
        body: early
            ? '${a.prayerTime.difference(a.at).inMinutes} minutes to go'
            : '${a.prayerLabel} has begun · ${DateFormat.jm().format(a.prayerTime)}',
        payload: '/faith',
      );
    }
  }

  /// Replaces every scheduled notification with an id in
  /// [base, base + size) by [items]. Used for routine reminders.
  Future<void> replaceRange({
    required int base,
    required int size,
    required String channelId,
    required String channelName,
    required List<ScheduledNote> items,
  }) async {
    if (kIsWeb) return;
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (p.id >= base && p.id < base + size) {
        await _plugin.cancel(id: p.id);
      }
    }
    if (items.isEmpty) return;
    await _android?.createNotificationChannel(AndroidNotificationChannel(
      channelId,
      channelName,
      importance: Importance.high,
    ));
    final mode = await canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
    );
    for (final n in items) {
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: tz.TZDateTime.from(n.at.toUtc(), tz.UTC),
        notificationDetails: details,
        androidScheduleMode: mode,
        title: n.title,
        body: n.body,
        payload: n.route,
      );
    }
  }
}

/// A generic one-off reminder.
class ScheduledNote {
  const ScheduledNote(this.id, this.at, this.title, this.body, this.route);
  final int id;
  final DateTime at;
  final String title;
  final String? body;
  final String? route;
}

/// Keeps scheduled reminders in sync with location, method and alert
/// settings. Watched once from the app root.
final prayerAlertSyncProvider = Provider<void>((ref) {
  // Only the fields that change prayer times trigger a re-plan
  // (not e.g. Quran font size or last-read position).
  ref.watch(faithSettingsProvider.select(
      (s) => (s.latitude, s.longitude, s.methodKey, s.hanafiAsr)));
  final alerts = ref.watch(prayerAlertSettingsProvider);
  // Re-plan when the calendar day changes too.
  ref.watch(todayProvider);
  final planned = planPrayerAlerts(
      faith: ref.read(faithSettingsProvider),
      alerts: alerts,
      now: DateTime.now());
  // Serialize: a quick run of setting changes must not interleave.
  _pending = _pending
      .then((_) => PrayerAlertService.instance.apply(planned))
      .catchError((Object e) {
    debugPrint('Prayer reminder scheduling failed: $e');
  });
});

Future<void> _pending = Future.value();
