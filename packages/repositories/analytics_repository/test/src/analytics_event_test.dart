import 'package:analytics_repository/analytics_repository.dart';
import 'package:test/test.dart';

void main() {
  // Names and property keys feed the provider's dashboards: a failure here
  // means a rename split an event's history in two.
  group('every event keeps its name and property keys', () {
    test('onboarding completed', () {
      const event = OnboardingCompleted();

      expect(event.name, 'onboarding_completed');
      expect(event.properties, isEmpty);
    });

    test('practice started', () {
      const event = PracticeStarted(mode: 'review', sectionCode: 'A');

      expect(event.name, 'practice_started');
      expect(event.properties, {'mode': 'review', 'section_code': 'A'});
    });

    test('exam started', () {
      const event = ExamStarted(examId: 'quick', questionCount: 10);

      expect(event.name, 'exam_started');
      expect(event.properties, {'exam_id': 'quick', 'question_count': 10});
    });

    test('exam finished', () {
      const event = ExamFinished(
        examId: 'long',
        questionCount: 60,
        correctAnswers: 45,
        passed: true,
      );

      expect(event.name, 'exam_finished');
      expect(event.properties, {
        'exam_id': 'long',
        'question_count': 60,
        'correct_answers': 45,
        'passed': true,
      });
    });
  });

  test('a fact that does not apply is left out, not sent as null', () {
    expect(const PracticeStarted(mode: 'standard').properties, {
      'mode': 'standard',
    });
  });

  test('events with the same facts are equal', () {
    expect(
      const ExamStarted(examId: 'quick', questionCount: 10),
      const ExamStarted(examId: 'quick', questionCount: 10),
    );
    expect(
      const ExamStarted(examId: 'quick', questionCount: 10),
      isNot(const ExamStarted(examId: 'long', questionCount: 10)),
    );
  });
}
