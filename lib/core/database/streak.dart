/// Pure streak calculation, extracted so it can be unit-tested without a
/// database.
///
/// Given the set of days a habit was completed (each normalized to midnight)
/// and [today], returns the length of the current consecutive-day streak
/// ending at today. A streak still counts if today hasn't been logged yet but
/// yesterday was (so the number doesn't drop to 0 until a full day is missed).
int computeStreak(Set<DateTime> loggedDays, DateTime today) {
  final normalized = loggedDays
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet();
  var cursor = DateTime(today.year, today.month, today.day);
  if (!normalized.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  var streak = 0;
  while (normalized.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}
