import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../exam_points_format.dart';

/// A group of simulacro settings, such as «Qué preguntas»: [rows] under
/// [label], on a card with hairlines between them.
///
/// The preset editor and a result's settings share it, so a result reads
/// like the preset it was taken with.
class ExamSettingsGroup extends StatelessWidget {
  const ExamSettingsGroup({super.key, required this.label, required this.rows});

  final Widget label;

  /// Usually [ExamSettingRow]s.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppLayout.cardRadius);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              style: AppListSectionStyle.of(context).labelTextStyle,
              child: label,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        AppSurface(
          style: AppSurfaceStyle(
            padding: EdgeInsets.zero,
            borderRadius: radius,
          ),
          child: ClipRRect(
            borderRadius: radius,
            // The rows' ink shows above the card's color.
            child: Material(
              type: MaterialType.transparency,
              child: AppListSection(children: rows),
            ),
          ),
        ),
      ],
    );
  }
}

/// A simulacro setting: [label] above its [value], tagged «Cambiado» when
/// [changed], and with [description] below, if any.
///
/// With [onTap], which opens what changes it, the row shows a chevron.
/// Without it, the row is read-only.
class ExamSettingRow extends StatelessWidget {
  const ExamSettingRow({
    super.key,
    required this.label,
    required this.value,
    this.description,
    this.changed = false,
    this.onTap,
  });

  /// The padding of the rows of an [ExamSettingsGroup].
  static const padding = EdgeInsets.fromLTRB(
    AppSpacing.space16,
    AppSpacing.space8 + 2,
    AppSpacing.space12,
    AppSpacing.space8 + 2,
  );

  final Widget label;

  /// The parts of the value, which wrap between them, such as
  /// [examScoringParts].
  final List<Widget> value;

  /// What the value means, such as how the questions were chosen.
  final Widget? description;
  final bool changed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final muted = theme.typography.label.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: colors.onSurfaceMuted,
    );

    return AppListRow(
      title: label,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.space2,
        children: [
          Wrap(
            spacing: AppSpacing.space8,
            runSpacing: AppSpacing.space4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...value,
              if (changed)
                AppPill(
                  style: AppPillStyle(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space4 + 2,
                      vertical: AppSpacing.space2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    textStyle: theme.typography.label.copyWith(fontSize: 11.5),
                  ),
                  child: Text(l10n.examPresetChanged),
                ),
            ],
          ),
          if (description case final description?)
            DefaultTextStyle.merge(
              style: muted.copyWith(fontWeight: FontWeight.w400, height: 1.4),
              child: description,
            ),
        ],
      ),
      onTap: onTap,
      style: AppListRowStyle(
        padding: padding,
        titleTextStyle: muted,
        subtitleTextStyle: theme.typography.body.copyWith(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: colors.onSurface,
        ),
      ),
    );
  }
}

/// The value of a scoring setting: what each kind of answer is worth, with
/// its name after it, "+1 (Acierto), +0 (Fallo), +0 (En blanco)", one part
/// each so that they wrap between them.
List<Widget> examScoringParts(AppLocalizations l10n, ExamScoring scoring) {
  final PointsExamScoring(
    :correctPoints,
    :incorrectPoints,
    :unansweredPoints,
  ) = switch (scoring) {
    final PointsExamScoring points => points,
  };
  final parts = [
    (correctPoints, l10n.examSettingsScoringCorrect),
    (incorrectPoints, l10n.examSettingsScoringIncorrect),
    (unansweredPoints, l10n.examSettingsScoringUnanswered),
  ];
  return [
    for (final (index, (points, answer)) in parts.indexed)
      _ScoringPart(
        points: points,
        answer: answer,
        isLast: index == parts.length - 1,
      ),
  ];
}

/// What one kind of answer is worth, with its name after it, such as
/// "+1 (Acierto),". The points are bold, and the comma is left out of the
/// last.
class _ScoringPart extends StatelessWidget {
  const _ScoringPart({
    required this.points,
    required this.answer,
    required this.isLast,
  });

  final double points;
  final String answer;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signed = ExamPointsFormat.alwaysSigned(l10n, points);
    final text =
        '${l10n.examPresetScoringPart(signed, answer)}'
        '${isLast ? '' : ','}';
    final start = text.indexOf(signed);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: signed,
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          TextSpan(
            text: text.substring(start + signed.length),
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
      softWrap: false,
    );
  }
}
