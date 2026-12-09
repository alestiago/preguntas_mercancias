import '../statistics/proportion.dart';
import 'report.dart';

/// Renders [sections] as one markdown document.
String renderMarkdownReport({
  required String title,
  required List<String> preamble,
  required List<ReportSection> sections,
}) {
  final buffer = StringBuffer()
    ..writeln('# $title')
    ..writeln();
  for (final paragraph in preamble) {
    buffer
      ..writeln(paragraph)
      ..writeln();
  }

  buffer
    ..writeln('## Contents')
    ..writeln();
  for (final (index, section) in sections.indexed) {
    buffer.writeln('${index + 1}. [${section.title}](#${section.id})');
  }
  buffer.writeln();

  for (final (index, section) in sections.indexed) {
    buffer
      ..writeln('<a id="${section.id}"></a>')
      ..writeln()
      ..writeln('## ${index + 1}. ${section.title}')
      ..writeln()
      ..writeln('**Tip under test:** ${section.question}  ')
      ..writeln('**Checked by:** ${section.checkedBy.label}')
      ..writeln();
    for (final block in section.blocks) {
      buffer
        ..write(_renderBlock(block))
        ..writeln();
    }
  }
  return buffer.toString();
}

String _renderBlock(ReportBlock block) => switch (block) {
  ReportText(:final markdown) => '$markdown\n',
  ProportionTable(:final rows, :final subject) => _table(
    headers: [
      subject,
      'n',
      'Hits',
      'Rate',
      '95% CI',
      'Chance',
      'Lift',
      'Verdict',
    ],
    rows: [
      for (final ProportionRow(:label, :proportion) in rows)
        _proportionCells(label, proportion),
    ],
  ),
  CountTable(:final headers, :final rows) => _table(
    headers: headers,
    rows: rows,
  ),
};

List<String> _proportionCells(String label, Proportion proportion) {
  final (:lower, :upper) = proportion.interval;
  return [
    label,
    '${proportion.total}',
    '${proportion.hits}',
    percent(proportion.rate),
    '${percent(lower)}–${percent(upper)}',
    percent(proportion.chance),
    proportion.total == 0 ? '—' : '×${proportion.lift.toStringAsFixed(2)}',
    proportion.verdict.label,
  ];
}

String _table({
  required List<String> headers,
  required List<List<String>> rows,
}) {
  if (rows.isEmpty) {
    return '_No questions qualify._\n';
  }
  String row(List<String> cells) =>
      '| ${cells.map((cell) => cell.replaceAll('|', r'\|').replaceAll('\n', ' ')).join(' | ')} |';
  return '${[
    row(headers),
    row([for (final _ in headers) '---']),
    ...rows.map(row),
  ].join('\n')}\n';
}

/// [rate] as a percentage with one decimal, like "34.2%".
String percent(double rate) => '${(rate * 100).toStringAsFixed(1)}%';
