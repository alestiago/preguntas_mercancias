import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/history/answer_history.dart';
import 'package:quiz_app/src/history/widgets/answer_history_list.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('renders and selects a question from the extracted list', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final question = QuizAppFixtures.questions().first;
    Question? selectedQuestion;
    final answer = QuestionAnswerRecord(
      questionCode: question.code,
      section: question.section,
      selectedOption: QuestionOption.a,
      correctOption: question.correctOption,
      answeredAt: DateTime(2026, 8, 2, 10),
    );

    await tester.pumpLocalizedPage(
      Scaffold(
        body: AnswerHistoryList(
          sections: [
            AnswerHistorySection(
              date: DateTime(2026, 8, 2),
              entries: [AnswerHistoryEntry(answer: answer, question: question)],
            ),
          ],
          hasMore: false,
          isLoadingMore: false,
          onLoadMore: () {},
          onQuestionSelected: (value) => selectedQuestion = value,
        ),
      ),
    );

    expect(find.text('dom, 2 ago 2026'), findsOneWidget);
    expect(find.text(question.prompt), findsOneWidget);
    expect(find.bySemanticsLabel('Incorrecta'), findsOneWidget);
    await tester.tap(find.text(question.prompt));

    expect(selectedQuestion, same(question));
    semantics.dispose();
  });

  testWidgets('requests an older bounded history prefix', (tester) async {
    var loadMoreCallCount = 0;

    await tester.pumpLocalizedPage(
      Scaffold(
        body: AnswerHistoryList(
          sections: const [],
          hasMore: true,
          isLoadingMore: false,
          onLoadMore: () => loadMoreCallCount += 1,
          onQuestionSelected: (_) {},
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('answer-history-load-more')));

    expect(loadMoreCallCount, 1);
  });
}
