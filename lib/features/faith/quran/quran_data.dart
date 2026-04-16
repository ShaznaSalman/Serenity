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
    required this.revelation,
  });
  final int number;
  final int ayahCount;
  final String arabicName;
  final String name; // transliterated, e.g. Al-Faatiha
  final String englishName; // e.g. The Opening
  final String revelation; // Meccan / Medinan
}

class Ayah {
  const Ayah(this.surah, this.number, this.arabic, this.english);
  final int surah;
  final int number;
  final String arabic;
  final String english;
}

class QuranData {
  QuranData(this.surahs, this._ayahs, this.juzStarts);

  final List<Surah> surahs;

  /// Ayahs per surah: `_ayahs[surah - 1][ayah - 1]`.
  final List<List<Ayah>> _ayahs;

  /// Start (surah, ayah) of each of the 30 juz.
  final List<(int, int)> juzStarts;

  List<Ayah> ayahsOf(int surah) => _ayahs[surah - 1];
  Ayah ayah(int surah, int ayah) => _ayahs[surah - 1][ayah - 1];
  Surah surah(int number) => surahs[number - 1];

  /// The basmala exactly as it appears in Al-Fatiha 1:1.
  String get basmala => ayah(1, 1).arabic;

  /// Tanzil prefixes ayah 1 of most surahs with the basmala. Mushafs show it
  /// as a header instead, so for display we split it off. The underlying text
  /// is untouched.
  ({bool hasBasmala, String text}) displayText(Ayah a) {
    if (a.number == 1 && a.surah != 1 && a.surah != 9) {
      final prefix = '$basmala ';
      if (a.arabic.startsWith(prefix)) {
        return (hasBasmala: true, text: a.arabic.substring(prefix.length));
      }
    }
    return (hasBasmala: false, text: a.arabic);
  }

  int juzOf(int surah, int ayah) {
    var juz = 1;
    for (var i = 0; i < juzStarts.length; i++) {
      final (s, a) = juzStarts[i];
      if (surah > s || (surah == s && ayah >= a)) juz = i + 1;
    }
    return juz;
  }
}

final quranDataProvider = FutureProvider<QuranData>((ref) async {
  final results = await Future.wait([
    rootBundle.loadString('assets/quran/quran-uthmani.txt'),
    rootBundle.loadString('assets/quran/en.pickthall.txt'),
    rootBundle.loadString('assets/quran/quran-data.xml'),
  ]);
  return compute(_parse, results);
});

QuranData _parse(List<String> files) {
  final meta = files[2];
  final surahRe = RegExp(
      r'<sura index="(\d+)" ayas="(\d+)" start="\d+" name="([^"]+)" '
      r'tname="([^"]+)" ename="([^"]+)" type="(\w+)"');
  final surahs = [
    for (final m in surahRe.allMatches(meta))
      Surah(
        number: int.parse(m[1]!),
        ayahCount: int.parse(m[2]!),
        arabicName: m[3]!,
        name: m[4]!,
        englishName: m[5]!,
        revelation: m[6]!,
      ),
  ];
  final juzRe = RegExp(r'<juz index="\d+" sura="(\d+)" aya="(\d+)"');
  final juz = [
    for (final m in juzRe.allMatches(meta)) (int.parse(m[1]!), int.parse(m[2]!)),
  ];

  Map<(int, int), String> lines(String file) {
    final out = <(int, int), String>{};
    for (final line in file.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final a = line.indexOf('|');
      final b = line.indexOf('|', a + 1);
      if (a < 0 || b < 0) continue;
      out[(int.parse(line.substring(0, a)), int.parse(line.substring(a + 1, b)))] =
          line.substring(b + 1).trimRight();
    }
    return out;
  }

  final ar = lines(files[0]);
  final en = lines(files[1]);
  final ayahs = [
    for (final s in surahs)
      [
        for (var i = 1; i <= s.ayahCount; i++)
          Ayah(s.number, i, ar[(s.number, i)] ?? '', en[(s.number, i)] ?? ''),
      ],
  ];
  return QuranData(surahs, ayahs, juz);
}
