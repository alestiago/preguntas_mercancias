import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../../support/exam_scoring_knobs.dart';
import '../../../../../../fixtures/widgetbook_fixtures.dart';
import '../../../../../../support/use_case_frame.dart';

final practiceSummaryQuestionTileComponent = WidgetbookComponent(
  name: 'PracticeSummaryQuestionTile',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final showsPoints = context.knobs.boolean(
          label: 'Shows points',
          initialValue: true,
        );
        final scoring = examScoringKnobs(context);
        final summary = WidgetbookFixtures.summary(
          correctCount: 1,
          incorrectCount: 1,
          unansweredCount: 1,
        );

        return UseCaseFrame(
          builder: (_) => AppListSection(
            label: const Text('Detalle de respuestas'),
            dividerIndent: 52,
            children: [
              for (final question in summary.questions)
                PracticeSummaryQuestionTile(
                  question: question,
                  scoring: showsPoints ? scoring : null,
                ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Question no longer in the bank',
      builder: (_) => UseCaseFrame(
        builder: (_) => const PracticeSummaryQuestionTile(
          question: PracticeSummaryQuestion(
            questionCode: '1A-099',
            section: '1A',
            correctOption: QuestionOption.c,
            selectedOption: QuestionOption.a,
            question: null,
          ),
          scoring: PointsExamScoring(incorrectPoints: -0.25),
        ),
      ),
    ),
  ],
);
