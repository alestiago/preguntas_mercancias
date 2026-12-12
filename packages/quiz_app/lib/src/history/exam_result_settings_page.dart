import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/app_page.dart';
import '../shared/exam_points_format.dart';

/// The settings a saved simulacro followed, read-only, in the order of the
/// preset editor.
///
/// They are the copy kept with the result, so editing or deleting the preset
/// later doesn't change them (ADR 0008).
class ExamResultSettingsPage extends StatelessWidget implements AppPage {
  /// Finds the name of the preset in tests.
  @visibleForTesting
  static const nameKey = ValueKey('exam-result-settings-name');

  /// Finds the question count in tests.
  @visibleForTesting
  static const questionCountKey = ValueKey(
    'exam-result-settings-question-count',
  );

  /// Finds when the results were shown in tests.
  @visibleForTesting
  static const feedbackKey = ValueKey('exam-result-settings-feedback');

  /// Finds whether terms showed their definitions in tests.
  @visibleForTesting
  static const termDefinitionsKey = ValueKey(
    'exam-result-settings-term-definitions',
  );

  /// Finds which questions came out in tests.
  @visibleForTesting
  static const drawKey = ValueKey('exam-result-settings-draw');

  /// Finds the points of a correct answer in tests.
  @visibleForTesting
  static const correctPointsKey = ValueKey(
    'exam-result-settings-correct-points',
  );

  /// Finds the points of an incorrect answer in tests.
  @visibleForTesting
  static const incorrectPointsKey = ValueKey(
    'exam-result-settings-incorrect-points',
  );

  /// Finds the points of an unanswered question in tests.
  @visibleForTesting
  static const unansweredPointsKey = ValueKey(
    'exam-result-settings-unanswered-points',
  );

  const ExamResultSettingsPage({
    super.key,
    required this.settings,
    required this.finishedAt,
    this.hasGlossary = false,
  });

  final ExamResultSettings settings;

  /// When the simulacro finished: when [settings] were copied.
  final DateTime finishedAt;

  /// Whether the bank has terms (ADR 0010). Only then do the settings say
  /// whether their definitions showed.
  final bool hasGlossary;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.examResultSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const sectionSpacing = SizedBox(height: AppSpacing.space28);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.examResultSettingsTitle)),
      body: SafeArea(
        child: AppContentFrame(
          child: ListView(
            padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
            children: [
              _CopyNote(settings: settings, finishedAt: finishedAt),
              const SizedBox(height: AppSpacing.space20),
              _ReadOnlyValue(
                key: ExamResultSettingsPage.nameKey,
                label: Text(l10n.examPresetNameLabel),
                value: Text(settings.presetName ?? l10n.officialExamName),
              ),
              const SizedBox(height: AppSpacing.space16),
              _ReadOnlyValue(
                key: ExamResultSettingsPage.questionCountKey,
                label: Text(l10n.examPresetQuestionCountLabel),
                value: Text('${settings.questionCount}'),
              ),
              sectionSpacing,
              _Section(
                label: Text(l10n.examSettingsFeedbackTitle),
                child: switch (settings.feedback) {
                  ImmediateExamFeedback() => _ReadOnlyValue(
                    key: ExamResultSettingsPage.feedbackKey,
                    value: Text(l10n.examSettingsFeedbackImmediate),
                    descriptions: [
                      Text(l10n.examResultSettingsFeedbackImmediateDescription),
                    ],
                  ),
                  EndOfExamFeedback() => _ReadOnlyValue(
                    key: ExamResultSettingsPage.feedbackKey,
                    value: Text(l10n.examSettingsFeedbackEndOfExam),
                    descriptions: [
                      Text(l10n.examResultSettingsFeedbackEndOfExamDescription),
                    ],
                  ),
                },
              ),
              if (hasGlossary) ...[
                sectionSpacing,
                _Section(
                  label: Text(l10n.examSettingsTermDefinitionsTitle),
                  child: switch (settings.termDefinitions) {
                    AvailableExamTermDefinitions() => _ReadOnlyValue(
                      key: ExamResultSettingsPage.termDefinitionsKey,
                      value: Text(l10n.examSettingsTermDefinitionsAvailable),
                      descriptions: [
                        Text(
                          l10n.examResultSettingsTermDefinitionsAvailableDescription,
                        ),
                      ],
                    ),
                    HiddenExamTermDefinitions() => _ReadOnlyValue(
                      key: ExamResultSettingsPage.termDefinitionsKey,
                      value: Text(l10n.examSettingsTermDefinitionsHidden),
                      descriptions: [
                        Text(
                          l10n.examResultSettingsTermDefinitionsHiddenDescription,
                        ),
                      ],
                    ),
                  },
                ),
              ],
              sectionSpacing,
              _Section(
                label: Text(l10n.examSettingsDrawTitle),
                child: _DrawValue(settings: settings),
              ),
              sectionSpacing,
              _Section(
                label: Text(l10n.examSettingsScoringTitle),
                child: _ScoringValues(scoring: settings.scoring),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says that these are the settings as they were, not the preset as it is.
class _CopyNote extends StatelessWidget {
  const _CopyNote({required this.settings, required this.finishedAt});

  final ExamResultSettings settings;
  final DateTime finishedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final local = finishedAt.toLocal();
    final date = intl.DateFormat.yMMMMd(l10n.localeName).format(local);
    final time = intl.DateFormat.Hm(l10n.localeName).format(local);

    return AppSurface(
      style: AppSurfaceStyle(
        color: colors.surfaceMuted,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12 + 2,
          vertical: AppSpacing.space12,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.space8 + 2,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(Icons.history, size: 18, color: colors.onSurfaceMuted),
          ),
          Expanded(
            child: Text(
              settings.presetName == null
                  ? l10n.examResultSettingsOfficialNote(date, time)
                  : l10n.examResultSettingsPresetNote(date, time),
              style: theme.typography.body.copyWith(
                fontSize: 13.5,
                color: colors.onSurfaceMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final Widget label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppListSection(
      label: label,
      style: const AppListSectionStyle(labelSpacing: AppSpacing.space8),
      children: [child],
    );
  }
}

/// A setting written out, where the editor has a control.
class _ReadOnlyValue extends StatelessWidget {
  const _ReadOnlyValue({
    super.key,
    this.label,
    required this.value,
    this.descriptions = const [],
  });

  final Widget? label;
  final Widget value;
  final List<Widget> descriptions;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label case final label?) ...[
            DefaultTextStyle.merge(
              style: theme.typography.label.copyWith(
                fontWeight: FontWeight.w500,
                color: colors.onSurfaceMuted,
              ),
              child: label,
            ),
            const SizedBox(height: AppSpacing.space4),
          ],
          DefaultTextStyle.merge(
            style: theme.typography.body.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
            child: value,
          ),
          for (final description in descriptions) ...[
            const SizedBox(height: AppSpacing.space2),
            DefaultTextStyle.merge(
              style: theme.typography.body.copyWith(
                fontSize: 13.5,
                color: colors.onSurfaceMuted,
              ),
              child: description,
            ),
          ],
        ],
      ),
    );
  }
}

class _DrawValue extends StatelessWidget {
  const _DrawValue({required this.settings});

  final ExamResultSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, description) = switch (settings.draw) {
      BalancedBySectionExamDraw() => (
        l10n.examSettingsDrawBalanced,
        l10n.examResultSettingsDrawBalancedDescription,
      ),
      UnansweredFirstExamDraw() => (
        l10n.examSettingsDrawUnansweredFirst,
        l10n.examResultSettingsDrawUnansweredFirstDescription,
      ),
      MistakesFirstExamDraw() => (
        l10n.examSettingsDrawMistakesFirst,
        l10n.examResultSettingsDrawMistakesFirstDescription,
      ),
    };

    return _ReadOnlyValue(
      key: ExamResultSettingsPage.drawKey,
      value: Text(name),
      descriptions: [
        Text(description),
        if (settings.searchText case final searchText?)
          Text(l10n.examResultSettingsSearch(searchText)),
      ],
    );
  }
}

/// The points of each kind of answer, as the editor's three boxes show them,
/// but without an outline so they don't look tappable.
class _ScoringValues extends StatelessWidget {
  const _ScoringValues({required this.scoring});

  final ExamScoring scoring;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final PointsExamScoring(
      :correctPoints,
      :incorrectPoints,
      :unansweredPoints,
    ) = switch (scoring) {
      final PointsExamScoring points => points,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space8 + 2,
        children: [
          Expanded(
            child: _PointsStat(
              key: ExamResultSettingsPage.correctPointsKey,
              label: l10n.examSettingsScoringCorrect,
              points: correctPoints,
            ),
          ),
          Expanded(
            child: _PointsStat(
              key: ExamResultSettingsPage.incorrectPointsKey,
              label: l10n.examSettingsScoringIncorrect,
              points: incorrectPoints,
            ),
          ),
          Expanded(
            child: _PointsStat(
              key: ExamResultSettingsPage.unansweredPointsKey,
              label: l10n.examSettingsScoringUnanswered,
              points: unansweredPoints,
            ),
          ),
        ],
      ),
    );
  }
}

class _PointsStat extends StatelessWidget {
  const _PointsStat({super.key, required this.label, required this.points});

  final String label;
  final double points;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;

    return AppStat(
      label: Text(label),
      value: Text(
        ExamPointsFormat.signed(AppLocalizations.of(context), points),
        style: TextStyle(
          color: points > 0
              ? colors.onCorrectContainer
              : points < 0
              ? colors.onIncorrectContainer
              : null,
        ),
      ),
      style: AppStatStyle(
        backgroundColor: colors.surfaceMuted,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12,
          vertical: AppSpacing.space8 + 2,
        ),
        valueTextStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
