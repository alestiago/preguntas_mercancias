import 'package:json_schema_builder/json_schema_builder.dart';

import '../models/question.dart';
import 'json_boundary.dart';

const _nonBlankPattern = r'\S';
const _optionCodes = ['A', 'B', 'C', 'D'];

/// The keys of a question in JSON, used by the codec and by the text parser of
/// `quiz_question_compiler`. They are the format of every compiled bank:
/// changing one breaks the banks until they are regenerated.
abstract final class QuestionJsonKeys {
  static const code = 'code';
  static const section = 'section';
  static const prompt = 'prompt';
  static const promptTerms = 'promptTerms';
  static const answers = 'answers';
  static const correctOption = 'correctOption';
  static const reference = 'reference';
  static const doctrinalReference = 'doctrinalReference';
  static const shuffleable = 'shuffleable';
}

/// The keys of an answer, in [QuestionJsonKeys.answers].
abstract final class QuestionAnswerJsonKeys {
  static const option = 'option';
  static const text = 'text';
}

/// The keys of a term, in [QuestionJsonKeys.promptTerms].
abstract final class QuestionTermJsonKeys {
  static const term = 'term';
  static const start = 'start';
  static const end = 'end';
}

/// Validates and maps questions at the JSON ingestion boundary.
abstract final class QuestionJsonCodec {
  static Future<Question> decode(Map<String, Object?> json) async {
    await throwIfInvalid(_questionSchema, json);
    // The schema can't check that prompt terms are inside the prompt.
    return withFormatExceptions(() => _questionFrom(json));
  }

  static Question _questionFrom(Map<String, Object?> json) {
    final rawAnswers = json[QuestionJsonKeys.answers]! as List<Object?>;
    final rawPromptTerms =
        json[QuestionJsonKeys.promptTerms] as List<Object?>? ?? const [];
    return Question(
      code: json[QuestionJsonKeys.code]! as String,
      section: json[QuestionJsonKeys.section]! as String,
      prompt: json[QuestionJsonKeys.prompt]! as String,
      answers: rawAnswers.cast<Map<String, Object?>>().map(_decodeAnswer),
      correctOption: QuestionOption.fromCode(
        json[QuestionJsonKeys.correctOption]! as String,
      ),
      reference: json[QuestionJsonKeys.reference] as String?,
      doctrinalReference: json[QuestionJsonKeys.doctrinalReference] as String?,
      shuffleable: json[QuestionJsonKeys.shuffleable] as bool? ?? true,
      promptTerms: rawPromptTerms.cast<Map<String, Object?>>().map(_decodeTerm),
    );
  }

  static Map<String, Object?> encode(Question question) {
    return {
      QuestionJsonKeys.code: question.code,
      QuestionJsonKeys.section: question.section,
      QuestionJsonKeys.prompt: question.prompt,
      if (question.promptTerms.isNotEmpty)
        QuestionJsonKeys.promptTerms: question.promptTerms
            .map(_encodeTerm)
            .toList(),
      QuestionJsonKeys.answers: question.answers.map(_encodeAnswer).toList(),
      QuestionJsonKeys.correctOption: question.correctOption.code,
      QuestionJsonKeys.reference: ?question.reference,
      QuestionJsonKeys.doctrinalReference: ?question.doctrinalReference,
      if (!question.shuffleable) QuestionJsonKeys.shuffleable: false,
    };
  }

  static QuestionAnswer _decodeAnswer(Map<String, Object?> json) {
    return QuestionAnswer(
      option: QuestionOption.fromCode(
        json[QuestionAnswerJsonKeys.option]! as String,
      ),
      text: json[QuestionAnswerJsonKeys.text]! as String,
    );
  }

  static Map<String, Object?> _encodeAnswer(QuestionAnswer answer) {
    return {
      QuestionAnswerJsonKeys.option: answer.option.code,
      QuestionAnswerJsonKeys.text: answer.text,
    };
  }

  static QuestionTerm _decodeTerm(Map<String, Object?> json) {
    return QuestionTerm(
      termId: json[QuestionTermJsonKeys.term]! as String,
      start: json[QuestionTermJsonKeys.start]! as int,
      end: json[QuestionTermJsonKeys.end]! as int,
    );
  }

  static Map<String, Object?> _encodeTerm(QuestionTerm term) {
    return {
      QuestionTermJsonKeys.term: term.termId,
      QuestionTermJsonKeys.start: term.start,
      QuestionTermJsonKeys.end: term.end,
    };
  }
}

final Schema _termSchema = S.object(
  required: [
    QuestionTermJsonKeys.term,
    QuestionTermJsonKeys.start,
    QuestionTermJsonKeys.end,
  ],
  additionalProperties: false,
  properties: {
    QuestionTermJsonKeys.term: S.string(pattern: _nonBlankPattern),
    QuestionTermJsonKeys.start: S.integer(minimum: 0),
    QuestionTermJsonKeys.end: S.integer(minimum: 1),
  },
);

final Schema _answerSchema = S.object(
  required: [QuestionAnswerJsonKeys.option, QuestionAnswerJsonKeys.text],
  additionalProperties: false,
  properties: {
    QuestionAnswerJsonKeys.option: S.string(enumValues: _optionCodes),
    QuestionAnswerJsonKeys.text: S.string(pattern: _nonBlankPattern),
  },
);

final Schema _answersSchema = S.combined(
  allOf: [
    S.list(
      items: _answerSchema,
      minItems: _optionCodes.length,
      maxItems: _optionCodes.length,
    ),
    for (final optionCode in _optionCodes)
      S.list(
        contains: S.object(
          required: [QuestionAnswerJsonKeys.option],
          properties: {
            QuestionAnswerJsonKeys.option: S.string(constValue: optionCode),
          },
        ),
        minContains: 1,
        maxContains: 1,
      ),
  ],
);

final Schema _questionSchema = S.object(
  required: [
    QuestionJsonKeys.code,
    QuestionJsonKeys.section,
    QuestionJsonKeys.prompt,
    QuestionJsonKeys.answers,
    QuestionJsonKeys.correctOption,
  ],
  additionalProperties: false,
  properties: {
    QuestionJsonKeys.code: S.string(pattern: _nonBlankPattern),
    QuestionJsonKeys.section: S.string(pattern: _nonBlankPattern),
    QuestionJsonKeys.prompt: S.string(pattern: _nonBlankPattern),
    QuestionJsonKeys.promptTerms: S.list(items: _termSchema),
    QuestionJsonKeys.answers: _answersSchema,
    QuestionJsonKeys.correctOption: S.string(enumValues: _optionCodes),
    QuestionJsonKeys.reference: S.string(pattern: _nonBlankPattern),
    QuestionJsonKeys.doctrinalReference: S.string(pattern: _nonBlankPattern),
    QuestionJsonKeys.shuffleable: S.boolean(),
  },
);
