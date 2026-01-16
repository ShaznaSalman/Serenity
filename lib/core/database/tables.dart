import 'package:drift/drift.dart';

/// Daily mood check-ins. [score] is 1 (low) .. 5 (great).
class Moods extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get score => integer()();
  TextColumn get note => text().nullable()();
}

/// Free-form journal entries, optionally tagged with a mood score.
class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();
  IntColumn get moodScore => integer().nullable()();
}

/// A trackable self-care habit (water, sleep, meditate, gym, ...).
