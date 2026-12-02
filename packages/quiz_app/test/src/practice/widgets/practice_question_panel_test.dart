import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/src/practice/question_answer_presentation.dart';
import 'package:quiz_app/src/practice/widgets/practice_question_panel.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('reports the canonical option selected from the panel', (
    tester,
  ) async {
    final question = buildQuestions().first;
    QuestionOption? selectedOption;

    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PracticeQuestionPanel(
            question: question,
            answerPresentation: QuestionAnswerPresentation.inSourceOrder(
              question,
            ),
            selectedOption: null,
            onAnswer: (option) => selectedOption = option,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('answer-B')));

    expect(selectedOption, QuestionOption.b);
  });

  testWidgets('uses semantic theme colors for answer results', (tester) async {
    final question = buildQuestions().first;

    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PracticeQuestionPanel(
            question: question,
            answerPresentation: QuestionAnswerPresentation.inSourceOrder(
              question,
            ),
            selectedOption: QuestionOption.a,
            onAnswer: (_) {},
          ),
        ),
      ),
    );

    final theme = testTheme;
    final resultColors = theme.colors;
    final correctButton = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('answer-B')),
    );
    final incorrectButton = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('answer-A')),
    );
    const disabled = {WidgetState.disabled};

    expect(
      correctButton.style?.backgroundColor?.resolve(disabled),
      resultColors.correctContainer,
    );
    expect(
      incorrectButton.style?.backgroundColor?.resolve(disabled),
      theme.colors.incorrectContainer,
    );
  });

  testWidgets('announces canonical selection and result status', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final question = buildQuestions().first;

    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PracticeQuestionPanel(
            question: question,
            answerPresentation: QuestionAnswerPresentation.inSourceOrder(
              question,
            ),
            selectedOption: QuestionOption.a,
            onAnswer: (_) {},
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('Opción A: Respuesta A. Elegida. Incorrecta'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Opción B: Respuesta B. Correcta'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('marks only the chosen option when results are hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final question = buildQuestions().first;
    final wrongOption = QuestionOption.values.firstWhere(
      (option) => option != question.correctOption,
    );

    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PracticeQuestionPanel(
            question: question,
            answerPresentation: QuestionAnswerPresentation.inSourceOrder(
              question,
            ),
            selectedOption: wrongOption,
            showsResult: false,
            onAnswer: (_) {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Correcta|Incorrecta')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Elegida')), findsOneWidget);
    semantics.dispose();
  });
}
