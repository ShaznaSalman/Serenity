import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

/// All journal entries, newest first.
final journalEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  return ref.watch(databaseProvider).watchJournalEntries();
});
