import '../report/markdown_report.dart';
import '../report/report.dart';
import 'question_analysis.dart';

/// Which laws and regulations come up most? Tip 13.
///
/// Reads each question's `reference` when the bank has them, and laws named in
/// the text of every question.
final class CitedSourcesAnalysis implements QuestionAnalysis {
  const CitedSourcesAnalysis();

  // The kind of law, then its number: "Ley 16/1987", "RD Legislativo
  // 1/2010", "Reglamento Comunitario (UE) 165/2014", "OM FOM/2861/2012".
  static final _lawPattern = RegExp(
    r'\b(Ley(?: Orgánica)?|Real Decreto(?:[- ]?[Ll]ey| Legislativo)?'
    r'|R\.?\s?D\.?(?:\s?(?:Legislativo|Ley|[Ll]eg\.?))?'
    r'|Decreto(?: Legislativo)?|(?:Orden|OM)(?: [A-Z]{2,4})?'
    r'|Reglamento(?: Comunitario)? \((?:CE|UE|CEE)\)(?: (?:n\.?º|nº|n\.?o|No\.?))?'
    r'|Directiva(?: \((?:CE|UE|CEE)\))?)[\s/]*(\d+/\d{2,4}(?:/[A-Z]+)?)',
  );

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final questions = input.questions.map((q) => q.question).toList();
    final byReference = <String, Set<String>>{};
    for (final question in questions) {
      if (question.reference case final reference?) {
        for (final source in referencedSources(reference)) {
          byReference.putIfAbsent(source, () => {}).add(question.code);
        }
      }
    }
    final inText = <String, Set<String>>{};
    for (final question in questions) {
      final text = [
        question.prompt,
        ...question.answers.map((answer) => answer.text),
      ].join('\n');
      for (final match in _lawPattern.allMatches(text)) {
        final source = normalizeSource('${match[1]} ${match[2]}');
        inText.putIfAbsent(source, () => {}).add(question.code);
      }
    }

    return ReportSection(
      id: 'cited_sources',
      title: 'The most cited laws and regulations',
      question: 'Which few laws account for most of the questions?',
      checkedBy: CheckedBy.script,
      blocks: [
        if (byReference.isNotEmpty) ...[
          ReportText(
            '### From the reference of each question\n\n'
            '${questions.where((q) => q.reference != null).length} of '
            '${questions.length} questions have a reference.',
          ),
          _ranking(byReference, questions.length),
        ],
        const ReportText('### Named in the prompt or the answers'),
        _ranking(inText, questions.length),
      ],
    );
  }

  CountTable _ranking(Map<String, Set<String>> codesBySource, int total) {
    final ranked = codesBySource.entries.toList()
      ..sort((a, b) => b.value.length - a.value.length);
    final covered = <String>{};
    return CountTable(
      headers: ['Source', 'Questions', 'Share', 'Cumulative coverage'],
      rows: [
        for (final MapEntry(key: source, value: codes) in ranked.take(25))
          [
            source,
            '${codes.length}',
            percent(codes.length / total),
            percent((covered..addAll(codes)).length / total),
          ],
      ],
    );
  }

  /// The laws in a question's reference, without articles: "RD 1211/1990,
  /// art. 6; Ley 16/1987, art. 22" gives "RD 1211/1990" and "Ley 16/1987".
  static List<String> referencedSources(String reference) => [
    for (final part in reference.split(
      RegExp(
        r'[;\n]|\by\b(?=\s+(?:Ley|RD|Real|Orden|Reglamento|Decreto|Directiva))',
      ),
    ))
      ?_sourceOf(part),
  ];

  static String? _sourceOf(String part) {
    final match = _lawPattern.firstMatch(part);
    if (match != null) {
      return normalizeSource('${match[1]} ${match[2]}');
    }
    // Something that names no numbered law, like "Código Civil, art. 1544".
    final name = part
        .split(RegExp(r',|\bart\.|\barts\.|\banexo\b', caseSensitive: false))
        .first
        .trim();
    final trimmed = name.replaceFirst(RegExp(r'\.$'), '');
    return trimmed.isEmpty ? null : trimmed;
  }

  /// One spelling per law: "R.D. 1211/1990" and "Real Decreto 1211/1990" are
  /// both "RD 1211/1990"; "Reglamento Comunitario (CE) 561/2006" and
  /// "Reglamento (CE) nº 561/2006" are both "Reglamento (CE) 561/2006".
  static String normalizeSource(String source) {
    return source
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'^(Real Decreto|R\.?\s?D\.?)(?= )'), 'RD')
        .replaceFirst(RegExp(r'^RD [Ll]eg\.?(?= )'), 'RD Legislativo')
        .replaceFirst(RegExp(r'^Orden(?= )'), 'OM')
        .replaceFirst('Reglamento Comunitario ', 'Reglamento ')
        .replaceFirstMapped(
          RegExp(r'\((CE|UE|CEE)\) (?:n\.?º|nº|n\.?o|No\.?) '),
          (match) => '(${match[1]}) ',
        )
        .trim();
  }
}
