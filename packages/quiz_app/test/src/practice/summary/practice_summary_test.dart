import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/session/practice_session.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_app/src/practice/session/session_answers.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  final questionA = _question(code: '1A01001', correctOption: QuestionOption.b);
  final questionB = _question(code: '1A01002', correctOption: QuestionOption.a);
  final questionC = _question(code: '1A01003', correctOption: QuestionOption.d);

  group('PracticeSummary', () {
    test('counts correct, incorrect and unanswered questions', () {
      final summary = PracticeSummary(
        questions: [
          PracticeSummaryQuestion.of(
            questionA,
            selectedOption: QuestionOption.b,
          ),
          PracticeSummaryQuestion.of(
            questionB,
            selectedOption: QuestionOption.b,
          ),
          PracticeSummaryQuestion.of(questionC, selectedOption: null),
        ],
        elapsedTime: Duration.zero,
        scoreRatio: 1 / 3,
      );

      expect(summary.totalQuestionCount, 3);
      expect(summary.answeredQuestionCount, 2);
      expect(summary.correctQuestionCount, 1);
      expect(summary.incorrectQuestionCount, 1);
      expect(summary.unansweredQuestionCount, 1);
    });

    test('scores a question without its text by its saved options', () {
      const missing = PracticeSummaryQuestion(
        questionCode: '1Z99999',
        section: '1Z',
        correctOption: QuestionOption.c,
        selectedOption: QuestionOption.c,
        question: null,
      );
      final summary = PracticeSummary(
        questions: const [missing],
        elapsedTime: Duration.zero,
        scoreRatio: 1,
      );

      expect(missing.isCorrect, isTrue);
      expect(summary.correctQuestionCount, 1);
    });

    test('supports value equality', () {
      PracticeSummary summary() => PracticeSummary(
        questions: [
          PracticeSummaryQuestion.of(
            questionA,
            selectedOption: QuestionOption.b,
          ),
        ],
        elapsedTime: const Duration(minutes: 1),
        scoreRatio: 1,
      );

      expect(summary(), summary());
      expect(summary().hashCode, summary().hashCode);
    });

    test('defensively copies its questions', () {
      final questions = [
        PracticeSummaryQuestion.of(questionA, selectedOption: QuestionOption.b),
      ];
      final summary = PracticeSummary(
        questions: questions,
        elapsedTime: Duration.zero,
        scoreRatio: 1,
      );

      questions.clear();

      expect(summary.questions, hasLength(1));
      expect(() => summary.questions.clear(), throwsUnsupportedError);
    });

    group('fromSession', () {
      test('freezes the questions, selections and score of a session', () {
        final summary = PracticeSummary.fromSession(
          session: PracticeSession.fromQuestions(
            questions: [questionA, questionB],
            answers: SessionAnswers(
              selectedOptionsByQuestionCode: {questionA.code: QuestionOption.b},
              correctAttemptCount: 1,
            ),
          ),
          elapsedTime: const Duration(minutes: 2),
        );

        expect(
          summary,
          PracticeSummary(
            questions: [
              PracticeSummaryQuestion.of(
                questionA,
                selectedOption: QuestionOption.b,
              ),
              PracticeSummaryQuestion.of(questionB, selectedOption: null),
            ],
            elapsedTime: const Duration(minutes: 2),
            scoreRatio: 0.5,
          ),
        );
      });

      test('scores an empty session as zero', () {
        final summary = PracticeSummary.fromSession(
          session: PracticeSession.fromQuestions(questions: const []),
          elapsedTime: Duration.zero,
        );

        expect(summary.scoreRatio, 0);
      });

      test('rejects attempt totals below the selected results', () {
        expect(
          () => PracticeSummary.fromSession(
            session: PracticeSession.fromQuestions(
              questions: [questionA],
              answers: SessionAnswers(
                selectedOptionsByQuestionCode: {
                  questionA.code: QuestionOption.b,
                },
              ),
            ),
            elapsedTime: Duration.zero,
          ),
          throwsArgumentError,
        );
      });
    });
  });
}

Question _question({
  required String code,
  required QuestionOption correctOption,
}) {
  return Question(
    code: code,
    section: '1A',
    prompt: 'Prompt for $code',
    answers: [
      for (final option in QuestionOption.values)
        QuestionAnswer(option: option, text: 'Answer ${option.code}'),
    ],
    correctOption: correctOption,
    reference: 'Norma',
  );
}
