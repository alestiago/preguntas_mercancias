import 'package:quiz_app/component_library.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/exam_scoring_knobs.dart';

final _finishedAt = DateTime(2026, 12, 9, 18, 40);

final examResultSettingsPageComponent = WidgetbookComponent(
  name: 'ExamResultSettingsPage',
  useCases: [
    WidgetbookUseCase(
      name: 'Preset',
      builder: (context) {
        final presetName = context.knobs.string(
          label: 'Preset name (empty for the official exam)',
          initialValue: 'Con penalización',
        );
        final questionCount = context.knobs.int.slider(
          label: 'Question count',
          initialValue: 40,
          min: 1,
          max: 200,
        );
        final feedback = context.knobs.object.segmented<ExamFeedback>(
          label: 'Feedback',
          options: const [EndOfExamFeedback(), ImmediateExamFeedback()],
          labelBuilder: (feedback) => switch (feedback) {
            EndOfExamFeedback() => 'end of exam',
            ImmediateExamFeedback() => 'immediate',
          },
        );
        final draw = context.knobs.object.segmented<ExamDraw>(
          label: 'Draw',
          options: const [
            MistakesFirstExamDraw(),
            UnansweredFirstExamDraw(),
            BalancedBySectionExamDraw(),
          ],
          labelBuilder: (draw) => switch (draw) {
            BalancedBySectionExamDraw() => 'all',
            UnansweredFirstExamDraw() => 'unanswered first',
            MistakesFirstExamDraw() => 'mistakes first',
          },
        );
        final searchText = context.knobs.string(
          label: 'Search (empty for the whole bank)',
          initialValue: '',
        );
        final hasGlossary = context.knobs.boolean(
          label: 'Bank has a glossary',
          initialValue: true,
        );
        final termDefinitions = context.knobs.object
            .segmented<ExamTermDefinitions>(
              label: 'Definitions of terms',
              options: const [
                AvailableExamTermDefinitions(),
                HiddenExamTermDefinitions(),
              ],
              labelBuilder: (termDefinitions) => switch (termDefinitions) {
                AvailableExamTermDefinitions() => 'available',
                HiddenExamTermDefinitions() => 'hidden',
              },
            );

        return ExamResultSettingsPage(
          settings: ExamResultSettings(
            presetName: presetName.trim().isEmpty ? null : presetName.trim(),
            questionCount: questionCount,
            feedback: feedback,
            searchText: searchText.trim().isEmpty ? null : searchText.trim(),
            scoring: examScoringKnobs(context),
            draw: draw,
            termDefinitions: termDefinitions,
          ),
          finishedAt: _finishedAt,
          hasGlossary: hasGlossary,
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Official exam',
      builder: (_) => ExamResultSettingsPage(
        settings: ExamResultSettings.officialExam(
          const ExamSpecification(id: 'official', questionCount: 30),
        ),
        finishedAt: _finishedAt,
        hasGlossary: true,
      ),
    ),
  ],
);
