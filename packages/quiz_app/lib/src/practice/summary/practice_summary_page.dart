import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;

import '../../../l10n/app_localizations.dart';
import '../../exam_attempts/exam_attempt_actions.dart';
import '../../navigation/app_navigator.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../../shared/format_elapsed_time.dart';
import '../launch/practice_launch.dart';
import '../launch/exam_origin.dart';
import '../practice_page.dart';
import 'practice_summary.dart';
import 'widgets/practice_summary_question_tile.dart';
import '../../navigation/app_page.dart';

enum PracticeSummaryReturnDestination { home, answerHistory, search }

class PracticeSummaryPage extends StatelessWidget implements AppPage {
  const PracticeSummaryPage({
    super.key,
    required this.summary,
    required this.returnDestination,
    this.exam,
    this.origin = const ExamOrigin.officialExam(),
  });

  final PracticeSummary summary;
  final PracticeSummaryReturnDestination returnDestination;

  /// The exam this summary is the result of. When set, the page offers to
  /// retake it and to review its mistakes. Null for other sessions, or when
  /// the exam no longer exists.
  final ExamSpecification? exam;

  /// Where [exam]'s rules and questions came from. A retake keeps it.
  final ExamOrigin origin;

  /// The questions still in the bank, in the order they were asked.
  List<Question> get _questionsInBank => [
    for (final question in summary.questions) ?question.question,
  ];

  /// The questions missed or skipped that are still in the bank.
  List<Question> get _mistakesInBank => [
    for (final question in summary.questions)
      if (!question.isCorrect) ?question.question,
  ];

  @override
  AnalyticsScreen get screen => AnalyticsScreen.practiceSummary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.practiceSummaryTitle)),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _SummaryHeader(summary: summary)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontalInset,
              ),
              sliver: SliverToBoxAdapter(
                child: AppListSection(
                  label: Text(l10n.practiceSummaryQuestionsTitle),
                  dividerIndent: 52,
                  children: [
                    for (final question in summary.questions)
                      PracticeSummaryQuestionTile(question: question),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.pageHorizontalInset,
                  AppSpacing.space24,
                  AppLayout.pageHorizontalInset,
                  AppSpacing.space20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.space8 + 2,
                  children: [
                    // Reviewing the mistakes is the next step to suggest;
                    // without mistakes, going back is.
                    if (_showsReviewMistakes)
                      AppButton(
                        key: const ValueKey('review-mistakes-button'),
                        onPressed: () => _reviewMistakes(context),
                        child: Text(l10n.practiceSummaryReviewMistakes),
                      ),
                    if (exam case final exam? when _questionsInBank.isNotEmpty)
                      AppButton(
                        key: const ValueKey('retake-exam-button'),
                        kind: AppButtonKind.secondary,
                        onPressed: () => _retakeExam(context, exam),
                        child: Text(l10n.practiceSummaryRetakeExam),
                      ),
                    AppButton(
                      key: ValueKey(returnDestination.buttonKey),
                      kind: _showsReviewMistakes
                          ? AppButtonKind.secondary
                          : AppButtonKind.primary,
                      onPressed: () => AppNavigator.pop(context),
                      child: Text(returnDestination.label(l10n)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _showsReviewMistakes => exam != null && _mistakesInBank.isNotEmpty;

  bool _shuffleAnswers(BuildContext context) {
    return context.read<SettingsBloc>().state.answerShuffleEnabled;
  }

  /// Pushes the review, so finishing it comes back to this summary.
  void _reviewMistakes(BuildContext context) {
    AppNavigator.push<void>(
      context,
      PracticePage(
        launch: practiceLaunchFactory.mistakeReview(
          questions: _mistakesInBank,
          shuffleAnswers: _shuffleAnswers(context),
        ),
      ),
    );
  }

  /// Replaces this summary with the new attempt, whose own summary goes back
  /// where this one would. A simulacro in progress must be discarded first
  /// (ADR 0009).
  Future<void> _retakeExam(BuildContext context, ExamSpecification exam) async {
    if (!await confirmReplacingExamAttempt(context) || !context.mounted) {
      return;
    }
    await AppNavigator.replace<void, void>(
      context,
      PracticePage(
        launch: practiceLaunchFactory.exam(
          exam: exam,
          origin: origin,
          questions: _questionsInBank,
          shuffleAnswers: _shuffleAnswers(context),
        ),
        summaryReturnDestination: returnDestination,
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.summary});

  final PracticeSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final scorePercentage = (summary.scoreRatio * 100).round();
    final incorrectCount = summary.questions
        .where((question) => question.isAnswered && !question.isCorrect)
        .length;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppLayout.pageHorizontalInset,
        AppSpacing.space12,
        AppLayout.pageHorizontalInset,
        AppSpacing.space28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.scorePill(
              summary.correctQuestionCount,
              summary.totalQuestionCount,
              scorePercentage,
            ),
            style: theme.typography.title.copyWith(
              fontSize: 36,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            l10n.practiceSummaryElapsedTime(
              formatElapsedTime(summary.elapsedTime),
            ),
            style: theme.typography.body.copyWith(
              fontSize: 14.5,
              color: colors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          // The score above already says it for screen readers.
          ExcludeSemantics(
            child: AppProgressBar(
              total: summary.totalQuestionCount,
              segments: [
                AppProgressSegment(
                  value: summary.correctQuestionCount,
                  color: colors.correct,
                ),
                AppProgressSegment(
                  value: incorrectCount,
                  color: colors.incorrect,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on PracticeSummaryReturnDestination {
  String get buttonKey => switch (this) {
    PracticeSummaryReturnDestination.home => 'back-to-home-button',
    PracticeSummaryReturnDestination.answerHistory =>
      'back-to-answer-history-button',
    PracticeSummaryReturnDestination.search => 'back-to-search-button',
  };

  String label(AppLocalizations l10n) => switch (this) {
    PracticeSummaryReturnDestination.home => l10n.backToHome,
    PracticeSummaryReturnDestination.answerHistory => l10n.backToAnswerHistory,
    PracticeSummaryReturnDestination.search => l10n.backToSearch,
  };
}
