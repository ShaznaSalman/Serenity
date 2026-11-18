import 'package:flutter_test/flutter_test.dart';
import 'package:serenity/core/database/app_database.dart';

void main() {
  test('dayOf normalizes to local midnight', () {
    final result = dayOf(DateTime(2026, 11, 5, 14, 37, 9));
    expect(result, DateTime(2026, 11, 5));
  });
}
