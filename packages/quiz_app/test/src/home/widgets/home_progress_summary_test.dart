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
          onOpenSearch: () {},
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

  testWidgets('opens the search from the bar under the practice title', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var searchOpened = false;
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
          onStartPendingPractice: () {},
          onOpenSearch: () => searchOpened = true,
        ),
      ),
    );

    final searchBar = find.byKey(HomeProgressSummary.searchButtonKey);
    expect(
      tester.getTopLeft(searchBar).dy,
      greaterThan(tester.getBottomLeft(find.text('Practicar')).dy),
    );
    expect(
      tester.getBottomLeft(searchBar).dy,
      lessThan(
        tester.getTopLeft(find.byKey(HomeProgressSummary.incorrectStatKey)).dy,
      ),
    );
    expect(
      tester.getSemantics(
        find.descendant(of: searchBar, matching: find.byType(InkWell)),
      ),
      matchesSemantics(
        label: 'Buscar preguntas',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );

    await tester.tap(searchBar);

    expect(searchOpened, isTrue);
    semantics.dispose();
  });
}
