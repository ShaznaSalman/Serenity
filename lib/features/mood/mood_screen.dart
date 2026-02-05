import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'mood_providers.dart';
import 'mood_scale.dart';

class MoodScreen extends ConsumerWidget {
  const MoodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentMoodsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mood')),
      body: recent.when(
        loading: () => const Center(child: CircularProgressIndicator()),
