import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/app_page.dart';
import '../shared/widgets/exam_settings_list.dart';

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

  /// Finds the points of each kind of answer in tests.
  @visibleForTesting
  static const scoringKey = ValueKey('exam-result-settings-scoring');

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
    const sectionSpacing = SizedBox(height: AppSpacing.space24);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.examResultSettingsTitle)),
      body: SafeArea(
        child: AppContentFrame(
          child: ListView(
            padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
            children: [
              _NameCard(settings: settings),
              sectionSpacing,
              ExamSettingsGroup(
                label: Text(l10n.examPresetQuestionsSection),
                rows: [
                  ExamSettingRow(
                    key: ExamResultSettingsPage.questionCountKey,
                    label: Text(l10n.examPresetQuestionCountRowLabel),
                    value: [
                      Text(l10n.examQuestionCount(settings.questionCount)),
                    ],
                  ),
                  _DrawRow(settings: settings),
                ],
              ),
              sectionSpacing,
              ExamSettingsGroup(
                label: Text(l10n.examPresetDuringExamSection),
                rows: [
                  switch (settings.feedback) {
                    ImmediateExamFeedback() => ExamSettingRow(
                      key: ExamResultSettingsPage.feedbackKey,
                      label: Text(l10n.examPresetFeedbackRowLabel),
                      value: [Text(l10n.examSettingsFeedbackImmediate)],
                      description: Text(
                        l10n.examResultSettingsFeedbackImmediateDescription,
                      ),
                    ),
                    EndOfExamFeedback() => ExamSettingRow(
                      key: ExamResultSettingsPage.feedbackKey,
                      label: Text(l10n.examPresetFeedbackRowLabel),
                      value: [Text(l10n.examSettingsFeedbackEndOfExam)],
                      description: Text(
                        l10n.examResultSettingsFeedbackEndOfExamDescription,
                      ),
                    ),
                  },
                  ExamSettingRow(
                    key: ExamResultSettingsPage.scoringKey,
                    label: Text(l10n.examSettingsScoringTitle),
                    value: examScoringParts(l10n, settings.scoring),
                  ),
                  if (hasGlossary)
                    switch (settings.termDefinitions) {
                      AvailableExamTermDefinitions() => ExamSettingRow(
                        key: ExamResultSettingsPage.termDefinitionsKey,
                        label: Text(l10n.examPresetTermDefinitionsTitle),
                        value: [
                          Text(l10n.examSettingsTermDefinitionsAvailable),
                        ],
                        description: Text(
                          l10n.examResultSettingsTermDefinitionsAvailableDescription,
                        ),
                      ),
                      HiddenExamTermDefinitions() => ExamSettingRow(
                        key: ExamResultSettingsPage.termDefinitionsKey,
                        label: Text(l10n.examPresetTermDefinitionsTitle),
                        value: [Text(l10n.examSettingsTermDefinitionsHidden)],
                        description: Text(
                          l10n.examResultSettingsTermDefinitionsHiddenDescription,
                        ),
                      ),
                    },
                ],
              ),
              sectionSpacing,
              _CopyNote(settings: settings, finishedAt: finishedAt),
            ],
          ),
        ),
      ),
    );
  }
}

/// The name of the preset, or of the official exam, on a muted card, as the
/// editor shows its name field.
class _NameCard extends StatelessWidget {
  const _NameCard({required this.settings});

  final ExamResultSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return AppSurface(
      style: AppSurfaceStyle(color: colors.surfaceMuted, side: BorderSide.none),
      child: MergeSemantics(
        key: ExamResultSettingsPage.nameKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.space4,
          children: [
            Text(
              l10n.examPresetNameLabel,
              style: theme.typography.label.copyWith(
                fontWeight: FontWeight.w500,
                color: colors.onSurfaceMuted,
              ),
            ),
            Text(
              settings.presetName ?? l10n.officialExamName,
              style: theme.typography.heading,
            ),
          ],
        ),
      ),
    );
  }
}

/// Says that these are the settings as they were, not the preset as it is,
/// on a card of its own below them.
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

/// Which questions came out, how they were chosen, and from which search.
class _DrawRow extends StatelessWidget {
  const _DrawRow({required this.settings});

  final ExamResultSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, description) = switch (settings.draw) {
      BalancedBySectionExamDraw() => (
        l10n.examPresetDrawBalancedTitle,
        l10n.examResultSettingsDrawBalancedDescription,
      ),
      UnansweredFirstExamDraw() => (
        l10n.examPresetDrawUnansweredFirstTitle,
        l10n.examResultSettingsDrawUnansweredFirstDescription,
      ),
      MistakesFirstExamDraw() => (
        l10n.examPresetDrawMistakesFirstTitle,
        l10n.examResultSettingsDrawMistakesFirstDescription,
      ),
    };

    return ExamSettingRow(
      key: ExamResultSettingsPage.drawKey,
      label: Text(l10n.examPresetDrawRowLabel),
      value: [Text(name)],
      description: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(description),
          if (settings.searchText case final searchText?)
            Text(l10n.examResultSettingsSearch(searchText)),
        ],
      ),
    );
  }
}
