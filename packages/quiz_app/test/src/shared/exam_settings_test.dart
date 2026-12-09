import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/src/shared/exam_settings.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('es'));
  const penalty = PointsExamScoring(incorrectPoints: -0.25);

  ExamResultRecord result({
    ExamScoring scoring = const PointsExamScoring(),
    ExamDraw draw = const BalancedBySectionExamDraw(),
    String? presetName,
  }) {
    return ExamResultRecord(
      id: 1,
      examId: QuizAppFixtures.exam.id,
      settings: ExamResultSettings(
        presetName: presetName,
        questionCount: 4,
        feedback: const EndOfExamFeedback(),
        scoring: scoring,
        draw: draw,
      ),
      startedAt: DateTime.utc(2026, 12, 9),
      finishedAt: DateTime.utc(2026, 12, 9, 0, 30),
      elapsedTime: const Duration(minutes: 30),
      correctCount: 2,
      incorrectCount: 1,
      unansweredCount: 1,
      scoreRatio: scoring.scoreRatio(
        correctCount: 2,
        incorrectCount: 1,
        unansweredCount: 1,
      ),
    );
  }

  group('examOfResult', () {
    test('follows the scoring and draw saved with the result', () {
      final exam = examOfResult(
        QuizAppFixtures.configuration,
        result(scoring: penalty, draw: const MistakesFirstExamDraw()),
      );

      expect(exam.scoring, penalty);
      expect(exam.draw, const MistakesFirstExamDraw());
      expect(exam.questionCount, 4);
    });
  });

  group('scoresInPoints', () {
    test('only when it is not one point per correct answer', () {
      expect(scoresInPoints(const PointsExamScoring()), isFalse);
      expect(scoresInPoints(penalty), isTrue);
      expect(scoresInPoints(const PointsExamScoring(correctPoints: 2)), isTrue);
    });
  });

  group('describeExamSettings', () {
    test('keeps the usual rules short', () {
      expect(
        describeExamSettings(
          l10n,
          const ExamSpecification(id: 'exam', questionCount: 30),
        ),
        '30 preguntas · corrección al final',
      );
    });

    test('adds the rules that differ', () {
      expect(
        describeExamSettings(
          l10n,
          const ExamSpecification(
            id: 'exam',
            questionCount: 40,
            draw: MistakesFirstExamDraw(),
            scoring: PointsExamScoring(
              correctPoints: 2,
              incorrectPoints: -0.5,
              unansweredPoints: -0.1,
            ),
          ),
        ),
        '40 preguntas · corrección al final · primero tus fallos · '
        'acierto +2 · fallo −0,5 · en blanco −0,1',
      );
    });
  });

  group('describeExamResultSettings', () {
    test('names the official exam alone', () {
      expect(
        describeExamResultSettings(l10n, result().settings),
        'Examen oficial',
      );
    });

    test('adds the rules of its preset', () {
      expect(
        describeExamResultSettings(
          l10n,
          result(
            presetName: 'Repaso',
            scoring: penalty,
            draw: const UnansweredFirstExamDraw(),
          ).settings,
        ),
        'Repaso · primero sin responder · fallo −0,25',
      );
    });
  });

  group('describeExamResultScore', () {
    test('counts correct answers with the usual scoring', () {
      expect(describeExamResultScore(l10n, result()), '2/4 (50%)');
    });

    test('gives points when its preset scores in points', () {
      expect(
        describeExamResultScore(l10n, result(scoring: penalty)),
        '1,75 de 4 puntos (44%)',
      );
    });
  });
}
