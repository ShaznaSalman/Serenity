import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/database_provider.dart';
import 'faith_providers.dart';
import 'faith_settings.dart';
import 'location_setup.dart';
import 'prayer_alerts.dart';

/// Faith hub: today's prayers, next-prayer countdown, and the tools.
class FaithScreen extends ConsumerWidget {
  const FaithScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(faithSettingsProvider);
