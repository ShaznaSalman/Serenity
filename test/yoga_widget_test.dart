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
  testWidgets('yoga hub, guided player, builder, dictionary', (tester) async {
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

    appRouter.go('/body');
    await settle();
    await tapFinder(find.text('Yoga'));
    expect(find.text('Sun Salutation × 5'), findsOneWidget);
    expect(find.text('Main yoga flow'), findsOneWidget);

    // Face yoga: first exercise, manual skip, then auto-advance on timer.
    await tapFinder(find.text('Face yoga'));
    expect(find.text('Cheek Puff'), findsOneWidget);
    expect(find.text('1 of 8 · 6m 10s left'), findsOneWidget);
    await tapFinder(find.byTooltip('Next pose'));
    expect(find.text('Other cheek'), findsOneWidget);
    await tester.pump(const Duration(seconds: 51));
    expect(find.text('Fish Face'), findsOneWidget);
    await tapFinder(find.text('How to do it'));
    expect(find.textContaining('Suck your cheeks in'), findsOneWidget);
    await tester.tapAt(const Offset(200, 80)); // close sheet
    await settle();

    // Leaving after >1 minute logs the practice.
    await tester.pump(const Duration(seconds: 15));
    appRouter.go('/body');
    await settle();
    final logged = await tester.runAsync(() => db.watchYogaSessions().first);
    expect(logged!.single.title, 'Face yoga');

    // Builder: Yin, 20 minutes.
    appRouter.push('/body/yoga/build');
    await settle();
    await tapFinder(find.text('Yin'));
    await tapFinder(find.text('Build my session'));
    expect(find.text('20-min Yin · 20 min'), findsOneWidget);
    expect(find.text('Easy Seat'), findsOneWidget);
    await tapFinder(find.text('Start'));
    expect(find.text('Easy Seat'), findsOneWidget);
    expect(find.text('Sukhasana'), findsOneWidget);
    appRouter.go('/body');
    await settle();

    // Dictionary search by Sanskrit name.
    appRouter.push('/body/yoga/poses');
    await settle();
    await tester.enterText(find.byType(TextField), 'kapota');
    await settle();
    expect(find.text('Sleeping Pigeon'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  });
}
