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
            GoRoute(path: '/more', builder: (_, _) => const MoreScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/breathing',
      builder: (_, _) => const BreathingScreen(),
    ),
    GoRoute(path: '/mood', builder: (_, _) => const MoodScreen()),
    GoRoute(path: '/journal', builder: (_, _) => const JournalScreen()),
    GoRoute(
      path: '/body/workout/:id',
      builder: (_, s) =>
          ActiveWorkoutScreen(id: int.tryParse(s.pathParameters['id']!) ?? -1),
    ),
    GoRoute(
      path: '/body/workouts',
      builder: (_, _) => const WorkoutHistoryScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (_, s) => WorkoutDetailScreen(
            id: int.tryParse(s.pathParameters['id']!) ?? -1,
            justFinished: s.uri.queryParameters['done'] == '1',
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/body/exercises',
      builder: (_, _) => const ExerciseLibraryScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (_, s) => ExerciseDetailScreen(
              id: int.tryParse(s.pathParameters['id']!) ?? -1),
        ),
      ],
    ),
    GoRoute(
      path: '/body/plans/:id',
      builder: (_, s) =>
          PlanScreen(id: int.tryParse(s.pathParameters['id']!) ?? -1),
    ),
    GoRoute(
        path: '/body/generate', builder: (_, _) => const GeneratorScreen()),
    GoRoute(
      path: '/body/yoga',
      builder: (_, _) => const YogaScreen(),
      routes: [
        GoRoute(path: 'build', builder: (_, _) => const YogaBuilderScreen()),
        GoRoute(path: 'poses', builder: (_, _) => const PoseDictionaryScreen()),
        GoRoute(
          path: 'play',
          builder: (_, s) => s.extra is YogaFlow
              ? YogaPlayerScreen(flow: s.extra! as YogaFlow)
              : const YogaScreen(),
        ),
        GoRoute(
          path: 'flows/:key',
          builder: (_, s) => YogaFlowRoute(flowKey: s.pathParameters['key']!),
        ),
        GoRoute(
          path: 'saved/:id',
          builder: (_, s) => SavedYogaFlowRoute(
              id: int.tryParse(s.pathParameters['id']!) ?? -1),
        ),
      ],
    ),
    GoRoute(
      path: '/body/programs',
      builder: (_, _) => const ProgramsScreen(),
      routes: [
        GoRoute(
          path: ':key',
          builder: (_, s) =>
              ProgramDetailScreen(programKey: s.pathParameters['key']!),
        ),
      ],
    ),
    GoRoute(
      path: '/body/plates',
      builder: (_, s) => PlateCalculatorScreen(
          initialKg: double.tryParse(s.uri.queryParameters['kg'] ?? '')),
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(path: '/plan', builder: (_, _) => const DayPlanScreen()),
    GoRoute(
      path: '/routines',
      builder: (_, _) => const RoutinesScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (_, state) => RoutineDetailScreen(
              id: int.tryParse(state.pathParameters['id']!) ?? -1),
          routes: [
            GoRoute(
              path: 'play',
              builder: (_, state) => RoutinePlayerScreen(
                  id: int.tryParse(state.pathParameters['id']!) ?? -1),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/faith/quran',
      builder: (_, _) => const QuranHomeScreen(),
      routes: [
        GoRoute(
          path: ':surah',
          builder: (_, state) => SurahReaderScreen(
            surah: (int.tryParse(state.pathParameters['surah']!) ?? 1)
                .clamp(1, 114),
            initialAyah: int.tryParse(state.uri.queryParameters['ayah'] ?? ''),
          ),
        ),
      ],
    ),
    GoRoute(path: '/faith/qibla', builder: (_, _) => const QiblaScreen()),
    GoRoute(path: '/faith/tasbih', builder: (_, _) => const TasbihScreen()),
    GoRoute(path: '/faith/duas', builder: (_, _) => const DuasScreen()),
    GoRoute(path: '/faith/fasting', builder: (_, _) => const FastingScreen()),
    GoRoute(
        path: '/faith/settings',
        builder: (_, _) => const FaithSettingsScreen()),
  ],
);

class _ScaffoldWithNavBar extends StatelessWidget {
  const _ScaffoldWithNavBar({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque),
            label: 'Faith',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Body',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_outlined),
            selectedIcon: Icon(Icons.track_changes),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
