import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/exam_points_format.dart';

/// One kind of answer whose points a preset sets.
enum ExamScoringField {
  correct,
  incorrect,
  unanswered;

  /// The points a preset may give: a correct answer must add some, and the
  /// others cannot add any (`PointsExamScoring`).
  ClosedRange<double> get range => switch (this) {
    correct => const ClosedRange(0.25, 10),
    incorrect || unanswered => const ClosedRange(-10, 0),
  };

  /// How much each tap of the stepper adds or takes away.
  static const step = 0.25;

  String label(AppLocalizations l10n) => switch (this) {
    correct => l10n.examSettingsScoringCorrect,
    incorrect => l10n.examSettingsScoringIncorrect,
    unanswered => l10n.examSettingsScoringUnanswered,
  };

  double pointsOf(PointsExamScoring scoring) => switch (this) {
    correct => scoring.correctPoints,
    incorrect => scoring.incorrectPoints,
    unanswered => scoring.unansweredPoints,
  };

  PointsExamScoring withPoints(PointsExamScoring scoring, double points) {
    return PointsExamScoring(
      correctPoints: this == correct ? points : scoring.correctPoints,
      incorrectPoints: this == incorrect ? points : scoring.incorrectPoints,
      unansweredPoints: this == unanswered ? points : scoring.unansweredPoints,
    );
  }
}

/// Points as the preset editor shows them: signed, green when they add and
/// red when they take away.
class ExamScoringPointsText extends StatelessWidget {
  const ExamScoringPointsText({super.key, required this.points});

  final double points;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return Text(
      ExamPointsFormat.signed(AppLocalizations.of(context), points),
      style: TextStyle(
        color: points > 0
            ? colors.onCorrectContainer
            : points < 0
            ? colors.onIncorrectContainer
            : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// The sheet that sets the points of every kind of answer, with the one the
/// person tapped highlighted. Each change reaches [onChanged] at once.
class ExamScoringSheet extends StatefulWidget {
  /// Finds the button that closes the sheet in tests.
  static const doneButtonKey = ValueKey('exam-scoring-sheet-done');

  /// Finds the row with the stepper of [field] in tests.
  static ValueKey<String> rowKey(ExamScoringField field) =>
      ValueKey('exam-scoring-sheet-${field.name}');

  const ExamScoringSheet({
    super.key,
    required this.scoring,
    required this.highlighted,
    required this.onChanged,
  });

  final PointsExamScoring scoring;
  final ExamScoringField highlighted;
  final ValueChanged<PointsExamScoring> onChanged;

  static Future<void> show(
    BuildContext context, {
    required PointsExamScoring scoring,
    required ExamScoringField highlighted,
    required ValueChanged<PointsExamScoring> onChanged,
  }) {
    return AppSheet.show<void>(
      context,
      builder: (_) => ExamScoringSheet(
        scoring: scoring,
        highlighted: highlighted,
        onChanged: onChanged,
      ),
    );
  }

  @override
  State<ExamScoringSheet> createState() => _ExamScoringSheetState();
}

class _ExamScoringSheetState extends State<ExamScoringSheet> {
  late PointsExamScoring _scoring = widget.scoring;

  void _change(ExamScoringField field, double points) {
    setState(() => _scoring = field.withPoints(_scoring, points));
    widget.onChanged(_scoring);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.examSettingsScoringTitle,
              style: theme.typography.heading,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          for (final field in ExamScoringField.values)
            Container(
              key: ExamScoringSheet.rowKey(field),
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space8 + 2,
              ),
              decoration: BoxDecoration(
                color: field == widget.highlighted ? colors.surfaceMuted : null,
                borderRadius: BorderRadius.circular(AppLayout.controlRadius),
              ),
              child: Row(
                spacing: AppSpacing.space12,
                children: [
                  Expanded(
                    child: Text(
                      field.label(l10n),
                      style: theme.typography.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 168,
                    child: AppNumberStepper(
                      value: AppNumberStepperValue(
                        value: field.range.clamp(field.pointsOf(_scoring)),
                        range: field.range,
                        step: ExamScoringField.step,
                      ),
                      onChanged: (points) => _change(field, points),
                      decrementIcon: Icon(
                        Icons.remove,
                        semanticLabel: l10n.examPresetPointsDecrease,
                      ),
                      incrementIcon: Icon(
                        Icons.add,
                        semanticLabel: l10n.examPresetPointsIncrease,
                      ),
                      valueLabel: ExamScoringPointsText(
                        points: field.pointsOf(_scoring),
                      ),
                      semanticLabel: field.label(l10n),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.space16),
          AppButton(
            key: ExamScoringSheet.doneButtonKey,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.examPresetScoringDone),
          ),
        ],
      ),
    );
  }
}
