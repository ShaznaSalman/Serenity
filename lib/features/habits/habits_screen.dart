import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'habits_providers.dart';

const _habitEmojis = ['💧', '😴', '🏋️', '🧘', '🚶', '📖', '🥗', '☀️', '💊', '✍️'];
const _habitColors = [
  Color(0xFF4DB6AC),
  Color(0xFF7986CB),
  Color(0xFFE57373),
  Color(0xFFFFB74D),
  Color(0xFF81C784),
  Color(0xFFBA68C8),
];

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});
