import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../faith_providers.dart';
import '../faith_settings.dart';
import 'quran_data.dart';

const arabicFont = 'AmiriQuran';

/// Surah index with search, bookmarks and "continue reading".
class QuranHomeScreen extends ConsumerStatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  ConsumerState<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends ConsumerState<QuranHomeScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(quranDataProvider);
    final settings = ref.watch(faithSettingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quran'),
          actions: [
            IconButton(
              tooltip: 'About the text',
              icon: const Icon(Icons.info_outline),
