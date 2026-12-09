import '../report/report.dart';
import 'question_analysis.dart';

/// Which authors and models do questions name? Tip 14.
///
/// Lists what follows "según" and names written in capitals. These are
/// candidates: an LLM or a person merges spellings and drops what is not an
/// author or a model.
final class NamedAuthorsAnalysis implements QuestionAnalysis {
  const NamedAuthorsAnalysis();

  static const _name = r"[A-ZÁÉÍÓÚÑ][\p{L}'.-]+";
  static final _accordingTo = RegExp(
    '[Ss]eg[uú]n (?:la |el |los |las )?($_name(?: (?:de |del |y )?$_name)*)',
    unicode: true,
  );
  // Two or more capitalised words in a row, not at the start of a sentence.
  static final _properName = RegExp(
    '(?<=[^.:¿?¡!\\n] )($_name(?: (?:de |del )?$_name)+)',
    unicode: true,
  );

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final accordingTo = <String, Set<String>>{};
    final properNames = <String, Set<String>>{};
    for (final question in input.questions.map((q) => q.question)) {
      final text = [
        question.prompt,
        ...question.answers.map((answer) => answer.text),
      ].join('\n');
      for (final match in _accordingTo.allMatches(question.prompt)) {
        accordingTo
            .putIfAbsent(_withoutFinalDot(match[1]!), () => {})
            .add(question.code);
      }
      for (final match in _properName.allMatches(text)) {
        // "INCORRECTA. Las": a sentence break, not a name.
        if (match[1]!.contains('. ')) continue;
        properNames
            .putIfAbsent(_withoutFinalDot(match[1]!), () => {})
            .add(question.code);
      }
    }

    return ReportSection(
      id: 'named_authors',
      title: 'Authors, models and institutions named',
      question:
          'Which authors, models or institutions do the questions name most, '
          'so they are worth knowing by heart?',
      checkedBy: CheckedBy.scriptAndLlm,
      blocks: [
        const ReportText('### After "según"'),
        _ranking(accordingTo),
        const ReportText(
          '### Capitalised names\n\nIncludes laws, bodies and places: read '
          'before drawing conclusions.',
        ),
        _ranking(properNames, limit: 40),
      ],
    );
  }

  CountTable _ranking(Map<String, Set<String>> codesByName, {int limit = 25}) {
    final ranked = codesByName.entries.toList()
      ..sort((a, b) => b.value.length - a.value.length);
    return CountTable(
      headers: ['Name', 'Questions', 'Examples'],
      rows: [
        for (final MapEntry(key: name, value: codes) in ranked.take(limit))
          [name, '${codes.length}', codes.take(3).join(', ')],
      ],
    );
  }

  // A name at the end of a sentence takes its full stop; an initial like
  // "R." keeps it only inside the name.
  static String _withoutFinalDot(String name) =>
      name.endsWith('.') ? name.substring(0, name.length - 1) : name;
}
