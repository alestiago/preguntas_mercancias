import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/home/bloc/home_bloc.dart';
import 'package:quiz_app/src/home/widgets/home_progress_summary.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  testWidgets('starts pending practice from the extracted summary', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var pendingStarted = false;
    final state = HomeData(
      catalog: QuestionCatalog(QuizAppFixtures.questions()),
      progressSnapshot: const QuestionProgressSnapshot.empty(),
    );

    await tester.pumpLocalizedPage(
      Scaffold(
        body: HomeProgressSummary(
          examQuestionCount: 30,
          state: state,
          onStartSimulacroPractice: () {},
          onStartReviewPractice: () {},
          onStartPendingPractice: () => pendingStarted = true,
        ),
      ),
    );

    expect(find.byKey(HomeProgressSummary.progressBarKey), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Progreso: 0 correctas, 0 por repasar y 2 pendientes.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(HomeProgressSummary.unansweredStatKey));

    expect(pendingStarted, isTrue);
    semantics.dispose();
  });
}
