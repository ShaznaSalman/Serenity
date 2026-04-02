import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'faith_providers.dart';
import 'faith_settings.dart';
import 'prayer_alerts.dart';

/// "Prayer reminders" block for the Faith settings screen.
class PrayerAlertsSection extends ConsumerStatefulWidget {
  const PrayerAlertsSection({super.key});

  @override
  ConsumerState<PrayerAlertsSection> createState() =>
      _PrayerAlertsSectionState();
}

class _PrayerAlertsSectionState extends ConsumerState<PrayerAlertsSection>
    with WidgetsBindingObserver {
  bool? _exact;
