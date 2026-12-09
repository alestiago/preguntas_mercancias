import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import '../analyzed_question.dart';
import '../classification/question_polarity.dart';
import '../report/report.dart';
import '../statistics/proportion.dart';

/// What every analysis of one bank reads.
final class BankAnalysisInput {
  const BankAnalysisInput({
    required this.manifest,
    required this.questions,
    this.glossary = Glossary.empty,
  });

  final QuestionBankManifest manifest;
  final List<AnalyzedQuestion> questions;
  final Glossary glossary;
}

/// One measurement of a bank, which settles one tip.
abstract interface class QuestionAnalysis {
  ReportSection analyze(BankAnalysisInput input);
}

/// Rows for all of [questions] and then for each polarity, counting those
/// [qualifies] keeps and, of them, those [hit] accepts.
///
/// Splitting by polarity matters: in a question that asks for the false
/// statement, a pattern of true statements points away from the key.
List<ProportionRow> rowsByPolarity(
  Iterable<AnalyzedQuestion> questions, {
  required bool Function(AnalyzedQuestion question) qualifies,
  required bool Function(AnalyzedQuestion question) hit,
  required double chance,
}) {
  final qualifying = questions.where(qualifies).toList();
  ProportionRow row(String label, Iterable<AnalyzedQuestion> subset) {
    final list = subset.toList();
    return ProportionRow(
      label,
      Proportion(
        hits: list.where(hit).length,
        total: list.length,
        chance: chance,
      ),
    );
  }

  return [
    row('All', qualifying),
    row(
      'Ask for the true one',
      qualifying.where((q) => q.polarity == QuestionPolarity.positive),
    ),
    row(
      'Ask for the false one',
      qualifying.where((q) => q.polarity == QuestionPolarity.negative),
    ),
  ];
}
