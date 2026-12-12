/// The Drift database of the apps' user data: tables, migrations, and how
/// exam rules are written into columns. A data client (ADR 0011): only
/// repositories and stores use it, never a feature.
library;

export 'src/exam_draw_codes.dart';
export 'src/exam_feedback_codes.dart';
export 'src/exam_scoring_columns.dart';
export 'src/exam_term_definitions_codes.dart';
export 'src/open_database_file.dart' show openDatabaseFile;
export 'src/quiz_database.dart';
