import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';

/// Prayer-time calculation methods offered in settings.
///
/// Each entry maps a stable key (what we persist) to a label and the
/// adhan_dart parameter preset.
class PrayerMethod {
  const PrayerMethod(this.key, this.label, this.build);
  final String key;
  final String label;
  final CalculationParameters Function() build;

  static final all = <PrayerMethod>[
    PrayerMethod('mwl', 'Muslim World League',
        CalculationMethodParameters.muslimWorldLeague),
    PrayerMethod('karachi', 'University of Islamic Sciences, Karachi',
        CalculationMethodParameters.karachi),
    PrayerMethod('egyptian', 'Egyptian General Authority',
        CalculationMethodParameters.egyptian),
    PrayerMethod('ummAlQura', 'Umm al-Qura, Makkah',
        CalculationMethodParameters.ummAlQura),
    PrayerMethod('dubai', 'Dubai', CalculationMethodParameters.dubai),
    PrayerMethod('qatar', 'Qatar', CalculationMethodParameters.qatar),
    PrayerMethod('kuwait', 'Kuwait', CalculationMethodParameters.kuwait),
    PrayerMethod('singapore', 'Singapore / Malaysia',
        CalculationMethodParameters.singapore),
    PrayerMethod('northAmerica', 'ISNA (North America)',
        CalculationMethodParameters.northAmerica),
    PrayerMethod('moonsighting', 'Moonsighting Committee',
        CalculationMethodParameters.moonsightingCommittee),
    PrayerMethod('turkiye', 'Diyanet (Türkiye)',
        CalculationMethodParameters.turkiye),
    PrayerMethod('tehran', 'Tehran', CalculationMethodParameters.tehran),
  ];

  static PrayerMethod byKey(String? key) =>
      all.firstWhere((m) => m.key == key, orElse: () => all.first);
}

/// Everything the Faith module needs to remember between launches.
class FaithSettings {
  const FaithSettings({
    this.latitude,
    this.longitude,
    this.placeName,
    this.methodKey = 'mwl',
    this.hanafiAsr = false,
    this.hijriOffset = 0,
    this.quranFontSize = 28,
    this.showTranslation = true,
    this.quranGoalMinutes = 10,
    this.lastReadSurah,
    this.lastReadAyah,
  });

  final double? latitude;
  final double? longitude;
