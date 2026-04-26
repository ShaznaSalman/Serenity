import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import 'faith_providers.dart';

class _Dhikr {
  const _Dhikr(this.name, this.arabic, this.meaning, this.target);
  final String name;
  final String arabic;
  final String meaning;
  final int target;
}

const _presets = <_Dhikr>[
  _Dhikr('SubhanAllah', 'سُبْحَانَ ٱللَّٰهِ', 'Glory be to Allah', 33),
  _Dhikr('Alhamdulillah', 'ٱلْحَمْدُ لِلَّٰهِ', 'All praise is for Allah', 33),
  _Dhikr('Allahu Akbar', 'ٱللَّٰهُ أَكْبَرُ', 'Allah is the Greatest', 34),
  _Dhikr('La ilaha illallah', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
