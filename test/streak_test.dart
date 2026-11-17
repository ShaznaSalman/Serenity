import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';
import 'package:serenity/core/database/streak.dart';

void main() {
  final today = DateTime(2026, 11, 5);
  DateTime d(int daysAgo) => today.subtract(Duration(days: daysAgo));

  group('computeStreak', () {
    test('no logs → 0', () {
      expect(computeStreak({}, today), 0);
    });

    test('logged today only → 1', () {
      expect(computeStreak({d(0)}, today), 1);
    });

    test('consecutive run ending today', () {
      expect(computeStreak({d(0), d(1), d(2)}, today), 3);
    });
