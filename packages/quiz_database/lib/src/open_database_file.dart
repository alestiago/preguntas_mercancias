import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the app's SQLite database file called [name], on every platform.
///
/// Every Drift database of the app opens its file through here, so they all
/// share one web runtime: `sqlite3.wasm` and `drift_worker.js` at the web
/// application root. Apps that share a web origin need different names.
QueryExecutor openDatabaseFile(String name) {
  return driftDatabase(
    name: name,
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
