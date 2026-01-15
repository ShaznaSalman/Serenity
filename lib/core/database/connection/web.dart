import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';

/// Both files live in `web/` and must match the drift version in pubspec.lock
/// (github.com/simolus3/drift/releases).
QueryExecutor openConnection() {
  return DatabaseConnection.delayed(Future(() async {
    final result = await WasmDatabase.open(
      databaseName: 'serenity',
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.js'),
    );
    debugPrint('Web database storage: ${result.chosenImplementation.name}');
    return result.resolvedExecutor;
  }));
}
