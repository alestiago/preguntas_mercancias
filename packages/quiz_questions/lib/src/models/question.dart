import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';

enum QuestionOption {
  a,
  b,
  c,
  d;

  factory QuestionOption.fromCode(String code) {
    return switch (code.trim().toUpperCase()) {
      'A' => QuestionOption.a,
      'B' => QuestionOption.b,
      'C' => QuestionOption.c,
      'D' => QuestionOption.d,
      _ => throw FormatException('Unknown question option: $code'),
    };
  }

  String get code => name.toUpperCase();
}

final class QuestionAnswer extends Equatable {
  const QuestionAnswer({required this.option, required this.text});

  final QuestionOption option;
  final String text;

  @override
  List<Object?> get props => [option, text];
}

/// A glossary term in a text of a question, as UTF-16 indices into that text,
/// like [String.substring].
final class QuestionTerm extends Equatable {
  const QuestionTerm({
    required this.termId,
    required this.start,
    required this.end,
  });

  /// The id of a term in the bank's glossary.
  final String termId;
  final int start;
  final int end;

  @override
  List<Object?> get props => [termId, start, end];
}

/// A valid canonical question.
///
/// Direct construction enforces the domain invariants relied on by answer
/// lookup and presentation: non-blank fields, exactly one answer for every
/// option, non-blank answer text, a present correct option, and prompt terms
/// inside the prompt, in order and without overlapping.
final class Question extends Equatable {
  factory Question({
    required String code,
    required String section,
    required String prompt,
    required Iterable<QuestionAnswer> answers,
    required QuestionOption correctOption,
    String? reference,
    String? doctrinalReference,
    bool shuffleable = true,
    Iterable<QuestionTerm> promptTerms = const [],
  }) {
    checkNotBlank(code, 'code');
    checkNotBlank(section, 'section');
    checkNotBlank(prompt, 'prompt');
    if (reference != null) {
      checkNotBlank(reference, 'reference');
    }
    if (doctrinalReference != null) {
      checkNotBlank(doctrinalReference, 'doctrinalReference');
    }

    final normalizedAnswers = List<QuestionAnswer>.unmodifiable(answers);
    if (normalizedAnswers.length != QuestionOption.values.length) {
      throw ArgumentError.value(
        normalizedAnswers,
        'answers',
        'Must contain exactly one answer for options A, B, C, and D.',
      );
    }

    final answerOptions = <QuestionOption>{};
    for (final answer in normalizedAnswers) {
      checkNotBlank(answer.text, 'answers.${answer.option.code}.text');
      if (!answerOptions.add(answer.option)) {
        throw ArgumentError.value(
          normalizedAnswers,
          'answers',
          'Contains duplicate option ${answer.option.code}.',
        );
      }
    }
    if (!answerOptions.contains(correctOption)) {
      throw ArgumentError.value(
        correctOption,
        'correctOption',
        'Must identify one of the question answers.',
      );
    }

    final normalizedPromptTerms = List<QuestionTerm>.unmodifiable(promptTerms);
    _requireTermsInside(normalizedPromptTerms, prompt, 'promptTerms');

    return Question._(
      code: code,
      section: section,
      prompt: prompt,
      answers: normalizedAnswers,
      correctOption: correctOption,
      reference: reference,
      doctrinalReference: doctrinalReference,
      shuffleable: shuffleable,
      promptTerms: normalizedPromptTerms,
    );
  }

  const Question._({
    required this.code,
    required this.section,
    required this.prompt,
    required this.answers,
    required this.correctOption,
    required this.reference,
    required this.doctrinalReference,
    required this.shuffleable,
    required this.promptTerms,
  });

  final String code;
  final String section;
  final String prompt;
  final List<QuestionAnswer> answers;
  final QuestionOption correctOption;

  /// The source that supports the answer, such as a law, when the bank has it.
  final String? reference;
  final String? doctrinalReference;

  /// Whether the answers can be presented in a random order.
  ///
  /// Some answers reference other options positionally (e.g. "Todas las
  /// anteriores" or "Las respuestas A y B son correctas"), so shuffling
  /// them would make the question incoherent.
  final bool shuffleable;

  /// The glossary terms in [prompt], in order.
  final List<QuestionTerm> promptTerms;

  QuestionAnswer get correctAnswer => answerFor(correctOption);

  /// Looks up an answer by its canonical identity.
  ///
  /// Returns `null` when the option is not part of this question. This is
  /// useful when displaying persisted data from a different bank edition.
  QuestionAnswer? answerForOrNull(QuestionOption option) {
    for (final answer in answers) {
      if (answer.option == option) {
        return answer;
      }
    }
    return null;
  }

  QuestionAnswer answerFor(QuestionOption option) {
    return answerForOrNull(option) ??
        (throw StateError(
          'Question $code does not contain option ${option.code}.',
        ));
  }

  bool isCorrect(QuestionOption option) {
    return option == correctOption;
  }

  @override
  List<Object?> get props => [
    code,
    section,
    prompt,
    answers,
    correctOption,
    reference,
    doctrinalReference,
    shuffleable,
    promptTerms,
  ];
}

/// Throws an [ArgumentError] unless [terms] are non-empty ranges of [text], in
/// order and without overlapping.
void _requireTermsInside(List<QuestionTerm> terms, String text, String name) {
  var previousEnd = 0;
  for (final term in terms) {
    checkNotBlank(term.termId, '$name.termId');
    RangeError.checkValidRange(
      term.start,
      term.end,
      text.length,
      '$name.start',
      '$name.end',
    );
    if (term.start == term.end || term.start < previousEnd) {
      throw ArgumentError.value(
        term,
        name,
        'Must not be empty, and must start after the previous term ends.',
      );
    }
    previousEnd = term.end;
  }
}
