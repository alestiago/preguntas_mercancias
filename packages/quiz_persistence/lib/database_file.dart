/// Opens an app database file, for packages that keep their own Drift
/// database, such as `quiz_search`'s index.
///
/// Kept apart from `quiz_persistence.dart`, which exposes stores and models
/// only, never the user's database.
library;

export 'src/database/open_database_file.dart' show openDatabaseFile;
