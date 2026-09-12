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

