import '../statistics/proportion.dart';

/// Who or what can settle a tip.
enum CheckedBy {
  script('Script'),
  scriptAndLlm('Script finds candidates, an LLM or a person reads them');

  const CheckedBy(this.label);

  final String label;
}

/// The findings of one analysis.
final class ReportSection {
  const ReportSection({
    required this.id,
    required this.title,
    required this.question,
    required this.checkedBy,
    required this.blocks,
  });

  /// Stable, for linking: `longest_option`.
  final String id;
  final String title;

  /// The tip it puts to the test, as a question.
  final String question;
  final CheckedBy checkedBy;
  final List<ReportBlock> blocks;
}

/// A piece of a [ReportSection].
sealed class ReportBlock {
  const ReportBlock();
}

/// Markdown text.
final class ReportText extends ReportBlock {
  const ReportText(this.markdown);

  final String markdown;
}

/// Rates compared with chance, one row per subset of questions.
final class ProportionTable extends ReportBlock {
  const ProportionTable(this.rows, {this.subject = 'Questions'});

  final List<ProportionRow> rows;

  /// What is counted: questions, answers…
  final String subject;
}

final class ProportionRow {
  const ProportionRow(this.label, this.proportion);

  final String label;
  final Proportion proportion;
}

/// Any other table.
final class CountTable extends ReportBlock {
  const CountTable({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<String>> rows;
}
