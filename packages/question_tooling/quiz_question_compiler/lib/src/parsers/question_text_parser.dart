import 'package:quiz_questions/question_ingestion.dart';

import 'labeled_records.dart';

final class QuestionTextParser {
  const QuestionTextParser({this.nonShuffleableCodes = const {}});

  /// Codes of questions whose answers must never be shuffled.
  ///
  /// Some answers reference other options positionally (e.g. "Todas las
  /// anteriores" or "Las respuestas A y B son correctas"), so shuffling
  /// them would make the question incoherent.
  final Set<String> nonShuffleableCodes;

  /// Reads the questions of [section] from [source].
  Future<List<Question>> parse(String source, {required String section}) async {
    final records = readLabeledRecords(
      source,
      labels: _labels,
      startLabel: _Field.code.label,
    );
    final questions = <Question>[];

    for (final record in records) {
      questions.add(await _questionFromRecord(record, section));
    }

    return List.unmodifiable(questions);
  }

  Future<Question> _questionFromRecord(
    Map<String, String> record,
    String section,
  ) async {
    final code = record[_Field.code.label];
    final json = <String, Object?>{
      QuestionJsonKeys.code: code,
      QuestionJsonKeys.section: section,
      QuestionJsonKeys.prompt: record[_Field.prompt.label],
      QuestionJsonKeys.answers: [
        for (final option in QuestionOption.values)
          if (record.containsKey(option.code))
            {
              QuestionAnswerJsonKeys.option: option.code,
              QuestionAnswerJsonKeys.text: record[option.code],
            },
      ],
      QuestionJsonKeys.correctOption: record[_Field.solution.label],
      QuestionJsonKeys.reference: ?record[_Field.reference.label],
      QuestionJsonKeys.doctrinalReference:
          ?record[_Field.doctrinalReference.label],
      if (code != null && nonShuffleableCodes.contains(code))
        QuestionJsonKeys.shuffleable: false,
    };

    try {
      return await QuestionJsonCodec.decode(json);
    } on FormatException catch (error) {
      throw FormatException('Invalid question record for "$code": $error');
    }
  }
}

enum _Field {
  code('COD'),
  prompt('PREGUNTA'),
  solution('SOLUCION'),
  reference('NORMA'),
  doctrinalReference('REFERENCIA DOCTRINAL');

  const _Field(this.label);

  final String label;
}

/// Every field of a question record, in the order they are written.
final _labels = [
  _Field.code.label,
  _Field.prompt.label,
  for (final option in QuestionOption.values) option.code,
  _Field.solution.label,
  _Field.reference.label,
  _Field.doctrinalReference.label,
];
