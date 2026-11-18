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

    test('yesterday logged but not today → still counts (grace day)', () {
      expect(computeStreak({d(1), d(2), d(3)}, today), 3);
    });

    test('gap two days ago breaks the streak', () {
      // today + yesterday logged, then a gap at day 2
      expect(computeStreak({d(0), d(1), d(3), d(4)}, today), 2);
    });

    test('only old logs (2+ days ago) → 0', () {
      expect(computeStreak({d(2), d(3)}, today), 0);
    });

    test('duplicate / unnormalized timestamps collapse to one day', () {
      final morning = DateTime(2026, 11, 5, 8);
      final evening = DateTime(2026, 11, 5, 22);
      expect(computeStreak({morning, evening}, today), 1);
    });

    test('long unbroken streak', () {
      final days = {for (var i = 0; i < 30; i++) d(i)};
      expect(computeStreak(days, today), 30);
    });
  });

  group('dayOf', () {
    test('strips time component', () {
      expect(dayOf(DateTime(2026, 11, 5, 14, 37, 9)), DateTime(2026, 11, 5));
    });

    test('is idempotent', () {
      final once = dayOf(DateTime(2026, 11, 5, 1, 2, 3));
      expect(dayOf(once), once);
    });
  });
}
