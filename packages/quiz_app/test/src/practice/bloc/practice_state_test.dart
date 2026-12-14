import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/bloc/practice_bloc.dart';
import 'package:quiz_app/src/practice/session/practice_session.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';
import 'package:quiz_app/src/practice/session/session_answers.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  group('PracticeLoaded', () {
    test('exposes immutable session collections', () {
      final questions = QuizAppFixtures.questions();
      final selections = <String, QuestionOption>{
        questions.first.code: QuestionOption.b,
      };
      final state = _state(
        questions: questions,
        selections: selections,
        correctAttempts: 1,
      );

      questions.clear();
      selections.clear();

      expect(state.questions, hasLength(2));
      expect(state.selectedOptionsByQuestionCode, {
        '1A01001': QuestionOption.b,
      });
      expect(() => state.questions.clear(), throwsUnsupportedError);
      expect(
        () => state.selectedOptionsByQuestionCode.clear(),
        throwsUnsupportedError,
      );
    });

    test('uses deep value equality for meaningful session data', () {
      final stateA = _state(
        selections: const {'1A01001': QuestionOption.b},
        correctAttempts: 1,
        incorrectAttempts: 2,
      );
      final stateB = _state(
        selections: const {'1A01001': QuestionOption.b},
        correctAttempts: 1,
        incorrectAttempts: 2,
      );

      expect(stateA, stateB);
      expect(stateA.hashCode, stateB.hashCode);
      expect(
        stateA.copyWith(practiceSession: stateA.practiceSession.moveTo(1)),
        isNot(stateA),
      );
    });

    test('keeps attempt totals when a review selection is reopened', () {
      final state = _state(
        configuration: const PracticeSessionConfiguration.review(),
        questions: [QuizAppFixtures.questions().first],
        selections: const {'1A01001': QuestionOption.a},
        correctAttempts: 1,
        incorrectAttempts: 2,
      );

      final reopened = state.copyWith(
        practiceSession: PracticeSession(
          questions: state.practiceSession.questions,
          answers: state.answers.reopenQuestion('1A01001'),
        ),
      );

      expect(reopened.answered, isFalse);
      expect(reopened.correctAttemptCount, 1);
      expect(reopened.incorrectAttemptCount, 2);
    });

    test('exposes a finish action that permits earlier skipped questions', () {
      final questions = QuizAppFixtures.questions();
      final state = _state(
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
        questions: questions,
        currentIndex: 1,
        selections: {questions.last.code: QuestionOption.a},
        correctAttempts: 1,
      );

      expect(
        state.completionPolicy,
        PracticeCompletionPolicy.finishAtTerminalQuestionAllowingSkipped,
      );
      expect(state.primaryAction, PracticePrimaryAction.finish);
      expect(state.isPrimaryActionEnabled, isTrue);
    });

    test('disables a terminal action until the current answer is saved', () {
      final questions = QuizAppFixtures.questions();
      final unanswered = _state(
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
        questions: questions,
        currentIndex: 1,
      );
      final saving = _state(
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
        questions: questions,
        currentIndex: 1,
        selections: {questions.last.code: QuestionOption.a},
        correctAttempts: 1,
        isRecordingAnswer: true,
      );

      expect(unanswered.primaryAction, PracticePrimaryAction.finish);
      expect(unanswered.isPrimaryActionEnabled, isFalse);
      expect(saving.isPrimaryActionEnabled, isFalse);
      expect(saving.exitPolicy, PracticeExitPolicy.blocked);
    });

    test('keeps moving between questions enabled while an answer is saved, '
        'so the footer does not flicker', () {
      // The current question is in the middle, so both ways are open.
      final questions = [
        ...QuizAppFixtures.questions(),
        QuizAppFixtures.longQuestion(),
      ];
      final saving = _state(
        questions: questions,
        currentIndex: 1,
        selections: {questions[1].code: QuestionOption.a},
        correctAttempts: 1,
        isRecordingAnswer: true,
      );

      expect(saving.primaryAction, PracticePrimaryAction.next);
      expect(saving.isPrimaryActionEnabled, isTrue);
      expect(saving.isPreviousActionEnabled, isTrue);
      expect(saving.exitPolicy, PracticeExitPolicy.blocked);
    });

    test('uses the same confirmation policy for every simulacro exit', () {
      final question = QuizAppFixtures.questions().first;
      final state = _state(
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
        questions: [question],
        selections: {question.code: QuestionOption.b},
        correctAttempts: 1,
      );

      expect(state.exitPolicy, PracticeExitPolicy.confirm);
    });

    test('confirms leaving a simulacro before its first answer', () {
      final state = _state(
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
      );

      expect(state.exitPolicy, PracticeExitPolicy.confirm);
    });

    test('leaves a practice session without asking', () {
      final question = QuizAppFixtures.questions().first;
      final state = _state(
        questions: [question],
        selections: {question.code: QuestionOption.b},
        correctAttempts: 1,
      );

      expect(state.exitPolicy, PracticeExitPolicy.allow);
    });
  });
}

PracticeLoaded _state({
  PracticeSessionConfiguration configuration =
      const PracticeSessionConfiguration.standard(),
  List<Question>? questions,
  int currentIndex = 0,
  Map<String, QuestionOption> selections = const {},
  int correctAttempts = 0,
  int incorrectAttempts = 0,
  bool isRecordingAnswer = false,
}) {
  return PracticeLoaded(
    configuration: configuration,
    practiceSession: PracticeSession.fromQuestions(
      questions: questions ?? QuizAppFixtures.questions(),
      currentIndex: currentIndex,
      answers: SessionAnswers(
        selectedOptionsByQuestionCode: selections,
        correctAttemptCount: correctAttempts,
        incorrectAttemptCount: incorrectAttempts,
      ),
    ),
    isRecordingAnswer: isRecordingAnswer,
  );
}
