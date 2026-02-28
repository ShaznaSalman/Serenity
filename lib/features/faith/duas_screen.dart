import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'faith_providers.dart';
import 'quran/quran_data.dart';

/// A dua taken directly from the Quran, referenced by verse range so the
/// displayed text always comes from the verified Tanzil source.
class _QuranDua {
  const _QuranDua(this.title, this.category, this.surah, this.from, [int? to])
      : to = to ?? from;
  final String title;
  final String category;
  final int surah, from, to;
}

const _quranDuas = <_QuranDua>[
