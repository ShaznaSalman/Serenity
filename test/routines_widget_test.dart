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
  testWidgets('add a template, open it, play a step, see the day plan',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.binding.setSurfaceSize(const Size(420, 900));
    // Always unmount, so the once-a-second clock stream stops even if an
    // expectation fails.
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    /// Lets database work (real async) and animations (fake time) finish.
    Future<void> settle() async {
      for (var k = 0; k < 3; k++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text(text));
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

    // Home shows the empty plan prompt.
    expect(find.text('Plan your day'), findsOneWidget);

    appRouter.push('/routines');
    await settle();
    await tapText('Add a routine');
    await tapText('Morning routine');

    // Detail screen for the new routine.
    expect(find.text('0 of 8 done today'), findsOneWidget);
    expect(find.text('Warm drink'), findsOneWidget);

    // Tick the first step from the checklist.
    await tester.tap(find.byType(Checkbox).first);
    await settle();
    expect(find.text('1 of 8 done today'), findsOneWidget);

    // Play continues from the first unfinished step.
    await tapText('Continue');
    expect(find.text('Step 2 of 8'), findsOneWidget);
    expect(find.text('Sun Salutation'), findsOneWidget);
    await tapText('Done');
    expect(find.text('Step 3 of 8'), findsOneWidget);
    // Skip doesn't tick the step.
    await tapText('Skip');
    expect(find.text('Step 4 of 8'), findsOneWidget);

    // A timed routine fills Today's plan.
    appRouter.go('/');
    await settle();
    appRouter.push('/routines');
    await settle();
    await tapText('Add routine');
    await tapText('Early riser day');
    expect(find.text('Wake up'), findsWidgets);

    appRouter.push('/plan');
    await settle();
    expect(find.text('Today’s plan'), findsOneWidget);
    expect(find.textContaining('of 46 done'), findsOneWidget);

    // Home now shows the plan card instead of the prompt.
    appRouter.go('/');
    await settle();
    expect(find.text('Plan your day'), findsNothing);
    expect(find.text('Full day'), findsOneWidget);

    // More tab reaches Settings.
    appRouter.go('/more');
    await settle();
    await tapText('Settings');
    expect(find.text('Appearance'), findsOneWidget);

    // Unmount inside the body: drift schedules a zero-length cleanup timer
    // on dispose, and Flutter checks for pending timers before tearDowns run.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  });
}
