import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/exam_scoring_knobs.dart';
import '../../../../../fixtures/widgetbook_fixtures.dart';
import '../../../../../support/use_case_frame.dart';

final answerVerdictBannerComponent = WidgetbookComponent(
  name: 'AnswerVerdictBanner',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final selectedOption = context.knobs.object.segmented(
          label: 'Selected option',
          options: QuestionOption.values,
          initialOption: QuestionOption.a,
          labelBuilder: (option) => option.code,
        );

        return _verdictUseCase(selectedOption);
      },
    ),
    WidgetbookUseCase(
      name: 'With points',
      builder: (context) {
        final isCorrect = context.knobs.boolean(
          label: 'Correct',
          initialValue: false,
        );
        final scoring = examScoringKnobs(context);
        return _verdictUseCase(
          isCorrect ? QuestionOption.c : QuestionOption.a,
          points: isCorrect ? scoring.correctPoints : scoring.incorrectPoints,
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Correct',
      builder: (_) => UseCaseFrame(
        builder: (_) => WidgetbookFixtures.verdictBanner(correct: true),
      ),
    ),
    WidgetbookUseCase(
      name: 'Incorrect',
      builder: (_) => UseCaseFrame(
        builder: (_) => WidgetbookFixtures.verdictBanner(correct: false),
      ),
    ),
  ],
);

final answerReferenceNoteComponent = WidgetbookComponent(
  name: 'AnswerReferenceNote',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final reference = context.knobs.string(
          label: 'Reference',
          initialValue: WidgetbookFixtures.question().reference ?? '',
        );

        return UseCaseFrame(
          builder: (_) => AnswerReferenceNote(reference: reference),
        );
      },
    ),
  ],
);

Widget _verdictUseCase(QuestionOption selectedOption, {double? points}) {
  final question = WidgetbookFixtures.question();
  return UseCaseFrame(
    builder: (_) => AnswerVerdictBanner(
      question: question,
      answerPresentation: QuestionAnswerPresentation.inSourceOrder(question),
      selectedOption: selectedOption,
      points: points,
    ),
  );
}
