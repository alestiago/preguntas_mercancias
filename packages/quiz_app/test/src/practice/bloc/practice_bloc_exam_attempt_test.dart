import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/bloc/practice_bloc.dart';
import 'package:quiz_app/src/practice/launch/practice_launch.dart';
import 'package:quiz_app/src/practice/session/practice_session_clock.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

final class _Clock implements PracticeSessionClock {
  @override
  Duration elapsed = const Duration(minutes: 3);
}

void main() {
  late FakeExamRepository store;
  late FakeStudyProgressRepository studyProgress;
  late _Clock clock;
  final questions = QuizAppFixtures.simulacroQuestions().take(3).toList();
  final startedAt = DateTime(2026, 12, 3, 9);

  setUp(() {
    store = FakeExamRepository.closedAfterTest();
    studyProgress = FakeStudyProgressRepository.closedAfterTest();
    clock = _Clock();
  });

  Future<PracticeBloc> started(PracticeLaunch launch) async {
    final bloc = PracticeBloc(
      launch: launch,
      studyProgressRepository: studyProgress,
      examRepository: store,
      sessionClock: clock,
      now: () => startedAt,
    )..add(const PracticeStarted());
    addTearDown(bloc.close);
    await pumpEventQueue();
    return bloc;
  }

  PracticeLaunch newSimulacro() => practiceLaunchFactory.exam(
    exam: QuizAppFixtures.exam,
    questions: questions,
    shuffleAnswers: false,
  );

  Future<void> answer(PracticeBloc bloc, QuestionOption option) async {
    bloc.add(AnswerPressed(option));
    await pumpEventQueue();
  }

  test('pausing saves a simulacro without answers', () async {
    final bloc = await started(newSimulacro());

    await bloc.saveExamAttempt();

    final saved = store.examAttempt!;
    expect(saved.answeredCount, 0);
    expect(saved.questions, hasLength(3));
  });

  test('saves the simulacro with each answer, from the first one', () async {
    final bloc = await started(newSimulacro());
    expect(store.savedExamAttempts, isEmpty);

    await answer(bloc, QuestionOption.a);

    final saved = store.examAttempt!;
    expect(saved.id, startedAt.microsecondsSinceEpoch);
    expect(saved.examId, QuizAppFixtures.exam.id);
    expect(
      saved.settings,
      ExamResultSettings.officialExam(QuizAppFixtures.exam),
    );
    expect(saved.elapsedTime, const Duration(minutes: 3));
    expect(saved.questions.map((question) => question.selectedOption), [
      QuestionOption.a,
      null,
      null,
    ]);
    expect(saved.questions.first.answerOrder, QuestionOption.values);
  });

  test('pausing saves where it is and the time', () async {
    final bloc = await started(newSimulacro());
    await answer(bloc, QuestionOption.a);
    bloc.add(const NextQuestionPressed());
    await pumpEventQueue();
    clock.elapsed = const Duration(minutes: 5);

    await bloc.saveExamAttempt();

    expect(store.examAttempt!.currentPosition, 1);
    expect(store.examAttempt!.elapsedTime, const Duration(minutes: 5));
  });

  test('once discarded, nothing saves it again', () async {
    final bloc = await started(newSimulacro());
    await answer(bloc, QuestionOption.a);

    await bloc.discardExamAttempt();
    await bloc.saveExamAttempt();
    bloc.add(const NextQuestionPressed());
    await pumpEventQueue();
    await answer(bloc, QuestionOption.a);

    expect(store.examAttempt, isNull);
    expect(studyProgress.recordedAnswers, hasLength(2));
  });

  test('a failed pause is reported, not thrown', () async {
    final bloc = await started(newSimulacro());
    await answer(bloc, QuestionOption.a);
    store.examAttemptSaveError = StateError('Save failed.');

    await expectLater(bloc.saveExamAttempt(), completes);
    // The attempt saved with the answer remains.
    expect(store.examAttempt!.answeredCount, 1);
  });

  test('other practice is never saved as a simulacro', () async {
    final bloc = await started(
      practiceLaunchFactory.mistakeReview(
        questions: questions,
        shuffleAnswers: false,
      ),
    );

    await answer(bloc, QuestionOption.a);
    await bloc.saveExamAttempt();

    expect(store.savedExamAttempts, isEmpty);
  });

  test('continues a paused simulacro with its id, answers and place', () async {
    final attempt = QuizAppFixtures.examAttempt(
      questions,
      answeredCount: 2,
      currentPosition: 2,
    );
    final bloc = await started(
      practiceLaunchFactory.resumedExam(
        attempt: attempt,
        exam: QuizAppFixtures.exam,
        catalog: QuestionCatalog(questions),
        shuffleAnswers: true,
      )!,
    );

    final state = bloc.state as PracticeLoaded;
    expect(bloc.examSessionId, attempt.id);
    expect(state.currentIndex, 2);
    expect(state.answers.selectedOptionsByQuestionCode, {
      questions[0].code: questions[0].correctOption,
      questions[1].code: questions[1].correctOption,
    });
    expect(state.answers.correctAttemptCount, 2);

    await answer(bloc, QuestionOption.b);
    expect(studyProgress.recordedAnswers.single.examSessionId, attempt.id);
    expect(store.examAttempt!.startedAt, attempt.startedAt);
  });

  test('a resumed launch keeps only the questions still in the bank', () {
    final attempt = QuizAppFixtures.examAttempt(questions);

    expect(
      practiceLaunchFactory.resumedExam(
        attempt: attempt,
        exam: QuizAppFixtures.exam,
        catalog: QuestionCatalog(questions.skip(1)),
        shuffleAnswers: false,
      ),
      isNotNull,
    );
    expect(
      practiceLaunchFactory.resumedExam(
        attempt: attempt,
        exam: QuizAppFixtures.exam,
        catalog: QuestionCatalog(const []),
        shuffleAnswers: false,
      ),
      isNull,
    );
  });

  test('the clock continues from the time already spent', () {
    final clock = StopwatchPracticeSessionClock(
      initialElapsed: const Duration(minutes: 8),
    );

    expect(clock.elapsed, greaterThanOrEqualTo(const Duration(minutes: 8)));
  });
}
