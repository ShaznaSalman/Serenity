import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../faith/faith_providers.dart';
import '../routines/routine_editors.dart' show routineColors;
import 'body_providers.dart';
import 'plan_screens.dart';
import 'program_library.dart';
import 'program_screens.dart';
import 'workout_logic.dart';
import 'workout_templates.dart';

class BodyScreen extends ConsumerWidget {
  const BodyScreen({super.key});

  @override
