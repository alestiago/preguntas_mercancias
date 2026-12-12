import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  group('exam draw codes', () {
    test('are the stored codes, which never change', () {
      expect(
        examDrawCode(const BalancedBySectionExamDraw()),
        'balancedBySection',
      );
      expect(examDrawCode(const UnansweredFirstExamDraw()), 'unansweredFirst');
      expect(examDrawCode(const MistakesFirstExamDraw()), 'mistakesFirst');
    });

    test('read back the draw they store', () {
      for (final draw in const <ExamDraw>[
        BalancedBySectionExamDraw(),
        UnansweredFirstExamDraw(),
        MistakesFirstExamDraw(),
      ]) {
        expect(examDrawFromCode(examDrawCode(draw)), draw);
      }
    });

    test('reject an unknown code', () {
      expect(() => examDrawFromCode('random'), throwsFormatException);
    });
  });

  group('exam term definitions codes', () {
    test('are the stored codes, which never change', () {
      expect(
        examTermDefinitionsCode(const AvailableExamTermDefinitions()),
        'available',
      );
      expect(
        examTermDefinitionsCode(const HiddenExamTermDefinitions()),
        'hidden',
      );
    });

    test('read back the term definitions they store', () {
      for (final termDefinitions in const <ExamTermDefinitions>[
        AvailableExamTermDefinitions(),
        HiddenExamTermDefinitions(),
      ]) {
        expect(
          examTermDefinitionsFromCode(examTermDefinitionsCode(termDefinitions)),
          termDefinitions,
        );
      }
    });

    test('reject an unknown code', () {
      expect(() => examTermDefinitionsFromCode('shown'), throwsFormatException);
    });
  });

  group('exam scoring columns', () {
    test('read back the scoring they store', () {
      const scoring = PointsExamScoring(
        correctPoints: 2,
        incorrectPoints: -0.5,
        unansweredPoints: -0.25,
      );

      final points = examScoringPoints(scoring);

      expect(
        examScoringFromPoints(
          correct: points.correct,
          incorrect: points.incorrect,
          unanswered: points.unanswered,
        ),
        scoring,
      );
    });

    test('reject points that no scoring gives', () {
      expect(
        () => examScoringFromPoints(correct: 0, incorrect: 0, unanswered: 0),
        throwsFormatException,
      );
      expect(
        () => examScoringFromPoints(correct: 1, incorrect: 1, unanswered: 0),
        throwsFormatException,
      );
      expect(
        () => examScoringFromPoints(
          correct: double.nan,
          incorrect: 0,
          unanswered: 0,
        ),
        throwsFormatException,
      );
    });
  });
}
