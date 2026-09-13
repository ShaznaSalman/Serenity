import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/voice.dart';
import '../body/workout_logic.dart' show formatSeconds;
import '../faith/faith_providers.dart';
import '../motion/motion_view.dart';
import 'yoga_builder.dart';
import 'yoga_library.dart';

final yogaSessionsProvider = StreamProvider<List<YogaSession>>((ref) {
  return ref.watch(databaseProvider).watchYogaSessions();
});

final savedYogaFlowsProvider = StreamProvider<List<SavedYogaFlow>>((ref) {
  return ref.watch(databaseProvider).watchSavedYogaFlows();
});

String flowToJson(YogaFlow f) =>
    jsonEncode([for (final s in f.steps) s.toJson()]);

YogaFlow flowFromSaved(SavedYogaFlow s) => YogaFlow(
      'saved_${s.id}',
      s.name,
      'Saved session',
      [
        for (final j in jsonDecode(s.steps) as List)
          FlowStep.fromJson((j as Map).cast<String, Object?>()),
      ],
      style: s.style,
