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
