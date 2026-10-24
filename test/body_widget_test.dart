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
