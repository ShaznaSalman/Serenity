import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../faith/faith_providers.dart';
import '../faith/faith_settings.dart';
import '../faith/prayer_alerts.dart';
import 'routine_logic.dart';
import 'routine_providers.dart';

/// Routine reminders use ids [_base, _base + _size).
const _base = 20000;
const _size = 2000;
const _perDay = 300;

/// How many days ahead routine reminders are planned. Kept short because
/// Android caps an app at roughly 500 pending alarms (prayer reminders
/// use up to 70 of those).
const routineAlertDays = 3;

