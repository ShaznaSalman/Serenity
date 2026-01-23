import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/breathing/breathing_screen.dart';
import '../../features/body/active_workout_screen.dart';
import '../../features/body/body_screen.dart';
import '../../features/body/exercise_screens.dart';
import '../../features/body/generator_screen.dart';
import '../../features/body/program_screens.dart';
import '../../features/body/history_screens.dart';
import '../../features/body/plan_screens.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/yoga/yoga_library.dart';
import '../../features/yoga/yoga_screens.dart';
import '../../features/faith/duas_screen.dart';
import '../../features/faith/faith_screen.dart';
import '../../features/faith/faith_settings_screen.dart';
import '../../features/faith/fasting_screen.dart';
import '../../features/faith/qibla_screen.dart';
import '../../features/faith/quran/quran_screens.dart';
import '../../features/faith/tasbih_screen.dart';
import '../../features/habits/habits_screen.dart';
import '../../features/journal/journal_screen.dart';
import '../../features/mood/mood_screen.dart';
import '../../features/more/more_screen.dart';
import '../../features/routines/day_plan.dart';
import '../../features/routines/routine_player_screen.dart';
import '../../features/routines/routines_screen.dart';
import '../../features/settings/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _ScaffoldWithNavBar(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/faith', builder: (_, _) => const FaithScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/body', builder: (_, _) => const BodyScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
                path: '/habits', builder: (_, _) => const HabitsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
