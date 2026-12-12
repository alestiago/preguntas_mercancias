import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  group('PracticeSessionConfiguration', () {
    test('defines capabilities for every mode', () {
      final cases = [
        (
          configuration: const PracticeSessionConfiguration.standard(),
          mode: PracticeMode.standard,
          reopensIncorrectAnswers: false,
          allowsNavigation: false,
          showsElapsedTime: false,
          showsTermDefinitions: true,
          showsExitAction: false,
          confirmsExit: false,
          usesFilteredEligibility: false,
          completionPolicy: PracticeCompletionPolicy.restartAtTerminalQuestion,
          destination: null,
        ),
        (
          configuration: const PracticeSessionConfiguration.review(),
          mode: PracticeMode.review,
          reopensIncorrectAnswers: true,
          allowsNavigation: false,
          showsElapsedTime: false,
          showsTermDefinitions: true,
          showsExitAction: false,
          confirmsExit: false,
          usesFilteredEligibility: true,
          completionPolicy:
              PracticeCompletionPolicy.finishWhenEligibleQuestionsExhausted,
          destination: PracticeCompletionDestination.previousRoute,
        ),
        (
          configuration: PracticeSessionConfiguration.pending(),
          mode: PracticeMode.pending,
          reopensIncorrectAnswers: false,
          allowsNavigation: false,
          showsElapsedTime: false,
          showsTermDefinitions: true,
          showsExitAction: false,
          confirmsExit: false,
          usesFilteredEligibility: true,
          completionPolicy:
              PracticeCompletionPolicy.finishWhenEligibleQuestionsExhausted,
          destination: PracticeCompletionDestination.previousRoute,
        ),
        (
          configuration: const PracticeSessionConfiguration.exam(
            exam: QuizAppFixtures.exam,
          ),
          mode: PracticeMode.exam,
          reopensIncorrectAnswers: false,
          allowsNavigation: true,
          showsElapsedTime: true,
          showsTermDefinitions: false,
          showsExitAction: true,
          confirmsExit: true,
          usesFilteredEligibility: false,
          completionPolicy:
              PracticeCompletionPolicy.finishAtTerminalQuestionAllowingSkipped,
          destination: PracticeCompletionDestination.summary,
        ),
        (
          configuration: const PracticeSessionConfiguration.singleQuestion(),
          mode: PracticeMode.singleQuestion,
          reopensIncorrectAnswers: false,
          allowsNavigation: false,
          showsElapsedTime: false,
          showsTermDefinitions: true,
          showsExitAction: false,
          confirmsExit: false,
          usesFilteredEligibility: false,
          completionPolicy:
              PracticeCompletionPolicy.finishAtTerminalQuestionAllowingSkipped,
          destination: PracticeCompletionDestination.previousRoute,
        ),
        (
          configuration: const PracticeSessionConfiguration.mistakeReview(),
          mode: PracticeMode.mistakeReview,
          reopensIncorrectAnswers: true,
          allowsNavigation: false,
          showsElapsedTime: false,
          showsTermDefinitions: true,
          showsExitAction: false,
          confirmsExit: false,
          usesFilteredEligibility: true,
          completionPolicy:
              PracticeCompletionPolicy.finishWhenEligibleQuestionsExhausted,
          destination: PracticeCompletionDestination.previousRoute,
        ),
      ];

      expect(cases.map((testCase) => testCase.mode), PracticeMode.values);

      for (final testCase in cases) {
        final configuration = testCase.configuration;
        expect(configuration.mode, testCase.mode);
        expect(
          configuration.allowsQuestionNavigation,
          testCase.allowsNavigation,
        );
        expect(configuration.showsElapsedTime, testCase.showsElapsedTime);
        expect(
          configuration.showsTermDefinitions,
          testCase.showsTermDefinitions,
        );
        expect(configuration.showsExitAction, testCase.showsExitAction);
        expect(configuration.confirmsExitAfterAnswer, testCase.confirmsExit);
        expect(
          configuration.usesFilteredQuestionEligibility,
          testCase.usesFilteredEligibility,
        );
        expect(
          configuration.reopensIncorrectAnswers,
          testCase.reopensIncorrectAnswers,
        );
        expect(configuration.completionPolicy, testCase.completionPolicy);
        expect(configuration.completionDestination, testCase.destination);
        expect(
          configuration.pendingOptions == null,
          testCase.mode != PracticeMode.pending,
        );
      }
    });

    test('shows the definitions of terms in a simulacro whose rules keep '
        'them', () {
      const configuration = PracticeSessionConfiguration.exam(
        exam: ExamSpecification(
          id: 'quick',
          questionCount: 10,
          termDefinitions: AvailableExamTermDefinitions(),
        ),
      );

      expect(configuration.showsTermDefinitions, isTrue);
    });

    test('defines launch defaults', () {
      const standard = PracticeSessionConfiguration.standard();
      const review = PracticeSessionConfiguration.review();
      final pending = PracticeSessionConfiguration.pending();
      const simulacro = PracticeSessionConfiguration.exam(
        exam: QuizAppFixtures.exam,
      );
      const singleQuestion = PracticeSessionConfiguration.singleQuestion();

      expect(standard.section, isNull);
      expect(review.section, isNull);
      expect(pending.section, isNull);
      expect(simulacro.section, isNull);
      expect(singleQuestion.section, isNull);
      expect(
        [
          standard,
          review,
          pending,
          simulacro,
          singleQuestion,
        ].map((configuration) => configuration.shuffleAnswers),
        everyElement(isTrue),
      );
    });
  });

  group('PendingPracticeOptions', () {
    test('contains pending-only batching and launch metadata', () {
      final options = PendingPracticeOptions(
        initialQuestionCount: 12,
        initialQuestionCountsBySection: {'1A': 7, '1B': 5},
      );
      final configuration = PracticeSessionConfiguration.pending(
        options: options,
      );

      expect(options.batchSize, 10);
      expect(options.loadThreshold, 5);
      expect(options.initialQuestionCount, 12);
      expect(options.initialQuestionCountsBySection, {'1A': 7, '1B': 5});
      expect(configuration.pendingOptions, same(options));
    });

    test('defensively copies counts and supports value equality', () {
      final counts = {'1A': 2};
      final options = PendingPracticeOptions(
        initialQuestionCount: 2,
        initialQuestionCountsBySection: counts,
      );
      final equalOptions = PendingPracticeOptions(
        initialQuestionCount: 2,
        initialQuestionCountsBySection: const {'1A': 2},
      );

      counts['1A'] = 99;

      expect(options.initialQuestionCountsBySection, {'1A': 2});
      expect(
        () => options.initialQuestionCountsBySection['1B'] = 1,
        throwsUnsupportedError,
      );
      expect(options, equalOptions);
      expect(options.hashCode, equalOptions.hashCode);
      expect(
        PracticeSessionConfiguration.pending(options: options),
        PracticeSessionConfiguration.pending(options: equalOptions),
      );
    });

    test('validates batching and display metadata at runtime', () {
      expect(() => PendingPracticeOptions(batchSize: 0), throwsArgumentError);
      expect(
        () => PendingPracticeOptions(loadThreshold: -1),
        throwsArgumentError,
      );
      expect(
        () => PendingPracticeOptions(initialQuestionCount: -1),
        throwsArgumentError,
      );
      expect(
        () => PendingPracticeOptions(
          initialQuestionCountsBySection: const {'1A': -1},
        ),
        throwsArgumentError,
      );
      expect(
        () => PendingPracticeOptions(
          initialQuestionCount: 2,
          initialQuestionCountsBySection: const {'1A': 1},
        ),
        throwsArgumentError,
      );
    });
  });
}
