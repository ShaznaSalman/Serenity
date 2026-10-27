import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/app.dart';
import 'package:serenity/core/app_providers.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/core/database/database_provider.dart';
import 'package:serenity/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('starter plans, log a set, finish, see the summary',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    Future<void> settle() async {
      for (var k = 0; k < 3; k++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> tapFinder(Finder f) async {
      if (f.evaluate().isEmpty) {
        // Lazily built lists don't create off-screen items, and tabs keep
        // their scroll position: look below first, then above.
        final list = find.byType(Scrollable).first;
        try {
          await tester.scrollUntilVisible(f, 300, scrollable: list, maxScrolls: 20);
        } catch (_) {
          await tester.scrollUntilVisible(f, -300, scrollable: list, maxScrolls: 40);
        }
      }
      await tester.ensureVisible(f);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(f);
      await settle();
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ],
      child: const SerenityApp(),
    ));
    await settle();

    // Body tab with no plans offers the starter plans.
    await tapFinder(find.text('Body'));
    expect(find.text('Start with your workout plan'), findsOneWidget);
    await tapFinder(find.text('Add starter plans'));
    expect(find.text('Core'), findsOneWidget);
    expect(find.text('Upper body'), findsOneWidget);

    // Open the Core plan and start it.
    await tapFinder(find.text('Core'));
    expect(find.text('Crunches'), findsOneWidget);
    await tapFinder(find.text('Start workout'));

    // Logger: first exercise with its planned reps.
    expect(find.text('Crunches'), findsOneWidget);
    expect(find.text('LAST TIME'), findsWidgets);
    await tapFinder(find.byTooltip('Done').first);
    expect(find.textContaining('Rest '), findsOneWidget);
    expect(find.textContaining('1/'), findsOneWidget); // 1 of n sets done

    // Finish: warns about unticked sets, then shows the summary.
    await tapFinder(find.text('Finish'));
    expect(find.text('Finish workout?'), findsOneWidget);
    await tapFinder(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Finish')));
    expect(find.text('Workout complete'), findsOneWidget);
    expect(find.textContaining('1 sets'), findsOneWidget);
    await tapFinder(find.widgetWithText(FilledButton, 'Done'));

    // History lists it; the library opens with filters.
    appRouter.push('/body/workouts');
    await settle();
    expect(find.text('Core'), findsOneWidget);
    appRouter.push('/body/exercises');
    await settle();
    expect(find.text('Exercises'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'plank');
    await settle();
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Side Plank'), findsOneWidget);
    await tapFinder(find.text('Plank'));
    expect(find.text('How to'), findsOneWidget);

    // Plate calculator.
    appRouter.push('/body/plates?kg=100');
    await settle();
    expect(find.text('Each side'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('quick workout and programs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    Future<void> settle() async {
      for (var k = 0; k < 3; k++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> tapFinder(Finder f) async {
      if (f.evaluate().isEmpty) {
        // Lazily built lists don't create off-screen items, and tabs keep
        // their scroll position: look below first, then above.
        final list = find.byType(Scrollable).first;
        try {
          await tester.scrollUntilVisible(f, 300, scrollable: list, maxScrolls: 20);
        } catch (_) {
          await tester.scrollUntilVisible(f, -300, scrollable: list, maxScrolls: 40);
        }
      }
      await tester.ensureVisible(f);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(f);
      await settle();
    }

    /// Tabs keep their scroll position; jump the Body list back to the top.
    Future<void> toBodyTop() async {
      appRouter.go('/body');
      await settle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await settle();
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ],
      child: const SerenityApp(),
    ));
    await settle();

    // Quick workout: build, then start straight into the logger.
    appRouter.go('/body');
    await settle();
    await tapFinder(find.text('Quick workout'));
    await tapFinder(find.text('Build my workout'));
    expect(find.textContaining(' exercises'), findsOneWidget);
    expect(find.byTooltip('Swap'), findsWidgets);
    await tapFinder(find.text('Start')); // FilledButton.icon (a subtype)
    expect(find.text('LAST TIME'), findsWidgets);
    expect(find.byTooltip('Turn voice on'), findsOneWidget);
    await tapFinder(find.text('Discard workout'));
    await tapFinder(find.widgetWithText(FilledButton, 'Discard'));

    // A bodyweight program needs no maxes.
    await toBodyTop();
    expect(find.text('Follow a program'), findsOneWidget);
    appRouter.push('/body/programs');
    await settle();
    await tapFinder(find.text('Bodyweight start'));
    await tapFinder(find.text('Start this program'));
    expect(find.text('Next session'), findsOneWidget);
    expect(find.textContaining('Week 1 · Day A'), findsWidgets);
    await tapFinder(find.text('Start session'));
    expect(find.text('Bodyweight Squat'), findsOneWidget);

    // Finish it: the program moves to Day B.
    await tapFinder(find.byTooltip('Done').first);
    await tapFinder(find.text('Finish'));
    await tapFinder(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Finish')));
    expect(find.text('Workout complete'), findsOneWidget);
    await toBodyTop();
    expect(find.textContaining('Next: Week 1 · Day B'), findsOneWidget);

    // A strength program asks for one-rep maxes first.
    appRouter.push('/body/programs/strength_foundations');
    await settle();
    await tapFinder(find.text('Start this program'));
    expect(find.text('Switch program?'), findsOneWidget);
    await tapFinder(find.widgetWithText(FilledButton, 'Switch'));
    await settle(); // history lookups for pre-filling maxes
    expect(find.text('Your one-rep maxes'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Barbell Back Squat'), '100');
    await tapFinder(find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Next session'), findsOneWidget);
    expect(find.textContaining('Barbell Back Squat: 3 × 8 @ 62.5 kg'),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  });
}
