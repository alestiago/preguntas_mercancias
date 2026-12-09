/// Turns a question bank's text sources into the JSON that apps load, and
/// loads that output from disk in tests. Needs `dart:io`: only bank tools and
/// tests use it, never an app.
library;

export 'package:quiz_questions/quiz_questions.dart';

export 'src/compiler/glossary_matcher.dart';
export 'src/compiler/load_compiled_question_bank.dart';
export 'src/compiler/question_bank_compiler.dart';
export 'src/parsers/glossary_text_parser.dart';
export 'src/parsers/labeled_records.dart' show readContentLines;
export 'src/parsers/question_text_parser.dart';
