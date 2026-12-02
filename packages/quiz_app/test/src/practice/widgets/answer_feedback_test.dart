import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/src/practice/question_answer_presentation.dart';
import 'package:quiz_app/src/practice/widgets/answer_feedback.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('announces feedback at narrow widths with large text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    final question = buildLongQuestion();

    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AnswerFeedbackSwitcher(
              answered: true,
              question: question,
              answerPresentation: QuestionAnswerPresentation.inSourceOrder(
                question,
              ),
              selectedOption: QuestionOption.b,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(RegExp('Incorrecta.*Respuesta correcta')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
