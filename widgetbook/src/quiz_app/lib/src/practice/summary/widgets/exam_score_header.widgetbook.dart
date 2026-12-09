import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../../support/exam_scoring_knobs.dart';
import '../../../../../../support/fixture_factory.dart';
import '../../../../../../support/use_case_frame.dart';

final examScoreHeaderComponent = WidgetbookComponent(
  name: 'ExamScoreHeader',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        int count(String label, int initialValue) => context.knobs.int.slider(
          label: label,
          initialValue: initialValue,
          min: 0,
          max: 40,
        );
        final correctCount = count('Correct', 30);
        final incorrectCount = count('Incorrect', 7);
        final unansweredCount = count('Unanswered', 3);
        final scoring = examScoringKnobs(context);
        // A result has at least one question.
        final summary = WidgetbookFixtures.summary(
          correctCount: correctCount,
          incorrectCount: incorrectCount,
          unansweredCount: correctCount + incorrectCount + unansweredCount == 0
              ? 1
              : unansweredCount,
          scoring: scoring,
        );

        return UseCaseFrame(
          padding: EdgeInsets.zero,
          builder: (_) => ExamScoreHeader(summary: summary, scoring: scoring),
        );
      },
    ),
  ],
);
