import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/fixture_factory.dart';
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
      name: 'Correct',
      builder: (_) => _verdictUseCase(QuestionOption.c),
    ),
    WidgetbookUseCase(
      name: 'Incorrect',
      builder: (_) => _verdictUseCase(QuestionOption.a),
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

Widget _verdictUseCase(QuestionOption selectedOption) {
  final question = WidgetbookFixtures.question();
  return UseCaseFrame(
    builder: (_) => AnswerVerdictBanner(
      question: question,
      answerPresentation: QuestionAnswerPresentation.inSourceOrder(question),
      selectedOption: selectedOption,
    ),
  );
}
