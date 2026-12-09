/// Measures patterns in a question bank (answer length, meta options,
/// polarity, cited laws…) to find study tips, and writes them as a report.
/// Needs `dart:io`: only bank tools use it, never an app.
library;

export 'src/analyses/answer_length_analysis.dart';
export 'src/analyses/cited_sources_analysis.dart';
export 'src/analyses/duplicate_questions_analysis.dart';
export 'src/analyses/glossary_coverage_analysis.dart';
export 'src/analyses/guessing_analysis.dart';
export 'src/analyses/key_letter_analysis.dart';
export 'src/analyses/key_quantities_analysis.dart';
export 'src/analyses/meta_option_analysis.dart';
export 'src/analyses/named_authors_analysis.dart';
export 'src/analyses/numeric_middle_analysis.dart';
export 'src/analyses/polarity_analysis.dart';
export 'src/analyses/question_analysis.dart';
export 'src/analyses/section_weight_analysis.dart';
export 'src/analyses/similar_answers_analysis.dart';
export 'src/analyses/word_marker_analysis.dart';
export 'src/analyzed_question.dart';
export 'src/classification/meta_option.dart';
export 'src/classification/numeric_option.dart';
export 'src/classification/question_polarity.dart';
export 'src/classification/word_markers.dart';
export 'src/question_bank_analysis.dart';
export 'src/report/markdown_report.dart';
export 'src/report/report.dart';
export 'src/statistics/proportion.dart';
export 'src/text/spanish_text.dart';
