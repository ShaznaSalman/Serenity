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
  final String? placeName;
  final String methodKey;
  final bool hanafiAsr;

  /// Days to add to the calculated Hijri date to match local moonsighting.
  final int hijriOffset;
  final double quranFontSize;
  final bool showTranslation;
  final int quranGoalMinutes;
  final int? lastReadSurah;
  final int? lastReadAyah;

  bool get hasLocation => latitude != null && longitude != null;

  Coordinates? get coordinates =>
      hasLocation ? Coordinates(latitude!, longitude!) : null;

  CalculationParameters get calculationParameters {
    final params = PrayerMethod.byKey(methodKey).build();
    params.madhab = hanafiAsr ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  FaithSettings copyWith({
    double? latitude,
    double? longitude,
    String? placeName,
    String? methodKey,
    bool? hanafiAsr,
    int? hijriOffset,
    double? quranFontSize,
    bool? showTranslation,
    int? quranGoalMinutes,
    int? lastReadSurah,
    int? lastReadAyah,
  }) {
    return FaithSettings(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      placeName: placeName ?? this.placeName,
      methodKey: methodKey ?? this.methodKey,
      hanafiAsr: hanafiAsr ?? this.hanafiAsr,
      hijriOffset: hijriOffset ?? this.hijriOffset,
      quranFontSize: quranFontSize ?? this.quranFontSize,
      showTranslation: showTranslation ?? this.showTranslation,
      quranGoalMinutes: quranGoalMinutes ?? this.quranGoalMinutes,
      lastReadSurah: lastReadSurah ?? this.lastReadSurah,
      lastReadAyah: lastReadAyah ?? this.lastReadAyah,
    );
  }
}

class FaithSettingsNotifier extends Notifier<FaithSettings> {
  static const _p = 'faith.';

  @override
  FaithSettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return FaithSettings(
      latitude: prefs.getDouble('${_p}lat'),
      longitude: prefs.getDouble('${_p}lng'),
      placeName: prefs.getString('${_p}place'),
      methodKey: prefs.getString('${_p}method') ?? 'mwl',
      hanafiAsr: prefs.getBool('${_p}hanafi') ?? false,
      hijriOffset: prefs.getInt('${_p}hijriOffset') ?? 0,
      quranFontSize: prefs.getDouble('${_p}fontSize') ?? 28,
      showTranslation: prefs.getBool('${_p}translation') ?? true,
      quranGoalMinutes: prefs.getInt('${_p}goal') ?? 10,
      lastReadSurah: prefs.getInt('${_p}lastSurah'),
      lastReadAyah: prefs.getInt('${_p}lastAyah'),
    );
  }

  Future<void> _save(FaithSettings s) async {
    state = s;
    final prefs = ref.read(sharedPreferencesProvider);
    if (s.latitude != null) await prefs.setDouble('${_p}lat', s.latitude!);
    if (s.longitude != null) await prefs.setDouble('${_p}lng', s.longitude!);
    if (s.placeName != null) await prefs.setString('${_p}place', s.placeName!);
    await prefs.setString('${_p}method', s.methodKey);
    await prefs.setBool('${_p}hanafi', s.hanafiAsr);
    await prefs.setInt('${_p}hijriOffset', s.hijriOffset);
    await prefs.setDouble('${_p}fontSize', s.quranFontSize);
    await prefs.setBool('${_p}translation', s.showTranslation);
    await prefs.setInt('${_p}goal', s.quranGoalMinutes);
    if (s.lastReadSurah != null) {
      await prefs.setInt('${_p}lastSurah', s.lastReadSurah!);
      await prefs.setInt('${_p}lastAyah', s.lastReadAyah ?? 1);
    }
  }

  Future<void> setLocation(double lat, double lng, {String? place}) =>
      _save(state.copyWith(latitude: lat, longitude: lng, placeName: place));
  Future<void> setMethod(String key) => _save(state.copyWith(methodKey: key));
  Future<void> setHanafiAsr(bool v) => _save(state.copyWith(hanafiAsr: v));
  Future<void> setHijriOffset(int v) =>
      _save(state.copyWith(hijriOffset: v.clamp(-2, 2)));
  Future<void> setQuranFontSize(double v) =>
      _save(state.copyWith(quranFontSize: v.clamp(18, 48)));
  Future<void> setShowTranslation(bool v) =>
      _save(state.copyWith(showTranslation: v));
  Future<void> setQuranGoal(int v) =>
      _save(state.copyWith(quranGoalMinutes: v.clamp(1, 240)));
  Future<void> setLastRead(int surah, int ayah) =>
      _save(state.copyWith(lastReadSurah: surah, lastReadAyah: ayah));
}

final faithSettingsProvider =
    NotifierProvider<FaithSettingsNotifier, FaithSettings>(
        FaithSettingsNotifier.new);
