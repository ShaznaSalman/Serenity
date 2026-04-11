import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Quran text: Tanzil Project (https://tanzil.net), Uthmani v1.1, CC BY 3.0.
/// English: M. M. Pickthall, via Tanzil. The asset files are shipped verbatim
/// (including their copyright blocks) as Tanzil's terms require; we only parse
/// them here and never alter the text.
const tanzilUrl = 'https://tanzil.net';
const quranCredit =
    'Quran text: Tanzil Project (tanzil.net), Uthmani v1.1, CC BY 3.0. '
    'English translation: M. M. Pickthall (via Tanzil).';

class Surah {
  const Surah({
    required this.number,
    required this.ayahCount,
    required this.arabicName,
    required this.name,
    required this.englishName,
