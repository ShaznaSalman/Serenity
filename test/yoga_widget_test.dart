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
