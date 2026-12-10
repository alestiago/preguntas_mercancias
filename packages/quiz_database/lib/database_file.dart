/// Opens an app database file, for packages that keep their own Drift
/// database, such as `quiz_search`'s index.
///
/// Kept apart from `quiz_database.dart`, so a package with its own database
/// never sees the user's.
library;

export 'src/open_database_file.dart' show openDatabaseFile;
