import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'faith_settings.dart';
import 'location_setup.dart';
import 'prayer_alerts_section.dart';
import 'quran/quran_screens.dart';

class FaithSettingsScreen extends ConsumerWidget {
  const FaithSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(faithSettingsProvider);
    final n = ref.read(faithSettingsProvider.notifier);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Faith settings')),
      body: ListView(
