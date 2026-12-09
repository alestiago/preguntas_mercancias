import 'package:flutter_test/flutter_test.dart';

import '../src/fixtures/widgetbook_fixtures.dart';

void main() {
  test('builds home progress through the real HomeData policy', () {
    final state = WidgetbookFixtures.homeProgress(
      correctCount: 4,
      incorrectCount: 3,
      unansweredCount: 2,
    );

    expect(state.correctQuestionCount, 4);
    expect(state.incorrectQuestionCount, 3);
    expect(state.unansweredQuestionCount, 2);
    expect(state.totalQuestionCount, 9);
  });

  test('supports the all-zero progress boundary', () {
    final state = WidgetbookFixtures.homeProgress(
      correctCount: 0,
      incorrectCount: 0,
      unansweredCount: 0,
    );

    expect(state.totalQuestionCount, 0);
  });

  test('can include a history record whose question is unavailable', () {
    final section = WidgetbookFixtures.historySection(
      date: DateTime(2026, 9, 20),
      entryCount: 2,
      includeMissingQuestion: true,
    );

    expect(section.entries, hasLength(2));
    expect(section.entries.last.question, isNull);
  });

  test('counts a summary by its real answers', () {
    final summary = WidgetbookFixtures.summary(
      correctCount: 3,
      incorrectCount: 2,
      unansweredCount: 1,
    );

    expect(summary.correctQuestionCount, 3);
    expect(summary.incorrectQuestionCount, 2);
    expect(summary.unansweredQuestionCount, 1);
  });

  test('alternates wrong and right answers in a history day', () {
    final section = WidgetbookFixtures.historySection(
      date: WidgetbookFixtures.historyDate,
      entryCount: 2,
    );

    expect(section.entries.map((entry) => entry.answer.isCorrect), [
      false,
      true,
    ]);
  });

  test('links the glossary term in the question prompt', () {
    final question = WidgetbookFixtures.questionWithGlossaryTerm();
    final term = question.promptTerms.single;

    expect(question.prompt.substring(term.start, term.end), 'EPOC');
    expect(WidgetbookFixtures.glossary.termOf(term.termId), isNotNull);
  });
}
