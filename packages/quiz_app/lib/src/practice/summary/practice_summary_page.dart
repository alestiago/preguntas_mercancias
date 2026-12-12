import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;

import '../../../l10n/app_localizations.dart';
import '../../exam_attempts/exam_attempt_actions.dart';
import '../../glossary/cubit/glossary_terms_cubit.dart';
import '../../history/exam_result_settings_page.dart';
import '../../navigation/app_navigator.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../../shared/format_elapsed_time.dart';
import '../launch/practice_launch.dart';
import '../launch/exam_origin.dart';
import '../practice_page.dart';
import 'practice_summary.dart';
import 'widgets/exam_score_header.dart';
import 'widgets/practice_summary_question_tile.dart';
import '../../navigation/app_page.dart';

enum PracticeSummaryReturnDestination { home, answerHistory, search }

class PracticeSummaryPage extends StatelessWidget implements AppPage {
  /// Finds the button that shows the settings the exam followed in tests.
  static const settingsButtonKey = ValueKey('exam-result-settings-button');

  /// Finds the button that reviews the mistakes in tests.
  static const reviewMistakesButtonKey = ValueKey('review-mistakes-button');

  /// Finds the button that retakes the exam in tests.
  static const retakeExamButtonKey = ValueKey('retake-exam-button');

  /// Finds the button that goes back to [destination] in tests.
  static ValueKey<String> returnButtonKey(
    PracticeSummaryReturnDestination destination,
  ) => ValueKey(destination.buttonKey);

  const PracticeSummaryPage({
    super.key,
    required this.summary,
    required this.returnDestination,
    this.exam,
    this.origin = const ExamOrigin.officialExam(),
    this.result,
  });

  final PracticeSummary summary;
  final PracticeSummaryReturnDestination returnDestination;

  /// The exam this summary is the result of. When set, the page offers to
  /// retake it and to review its mistakes. Null for other sessions, or when
  /// the exam no longer exists.
  final ExamSpecification? exam;

  /// Where [exam]'s rules and questions came from. A retake keeps it.
  final ExamOrigin origin;

  /// The saved simulacro this summary shows, whose settings open from the
  /// top bar. Null for other sessions.
  final ExamResultRecord? result;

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
      appBar: AppTopBar(
        title: Text(l10n.practiceSummaryTitle),
        actions: [
          if (result case final result?) _ResultSettingsButton(result: result),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              // Points say more than the count of correct answers only when
              // the rules are not one point per correct answer.
              child: summary.scoresInPoints
                  ? ExamScoreHeader(summary: summary)
                  : _SummaryHeader(summary: summary),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontalInset,
              ),
              sliver: SliverToBoxAdapter(
                child: _QuestionsSection(summary: summary),
              ),
            ),
            SliverToBoxAdapter(
              child: _Actions(
                returnDestination: returnDestination,
                onReviewMistakes: _showsReviewMistakes
                    ? () => _reviewMistakes(context)
                    : null,
                onRetakeExam: switch (exam) {
                  final exam? when _questionsInBank.isNotEmpty =>
                    () => _retakeExam(context, exam),
                  _ => null,
                },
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

/// Opens the settings the saved simulacro followed.
class _ResultSettingsButton extends StatelessWidget {
  const _ResultSettingsButton({required this.result});

  final ExamResultRecord result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.space8),
      child: IconButton(
        key: PracticeSummaryPage.settingsButtonKey,
        tooltip: AppLocalizations.of(context).examResultSettingsOpen,
        onPressed: () => AppNavigator.push<void>(
          context,
          ExamResultSettingsPage(
            settings: result.settings,
            finishedAt: result.finishedAt,
            hasGlossary: context
                .read<GlossaryTermsCubit>()
                .state
                .terms
                .isNotEmpty,
          ),
        ),
        icon: const Icon(Icons.info_outline),
      ),
    );
  }
}

/// Every question asked, in order, with how it ended.
class _QuestionsSection extends StatelessWidget {
  const _QuestionsSection({required this.summary});

  final PracticeSummary summary;

  @override
  Widget build(BuildContext context) {
    return AppListSection(
      label: Text(AppLocalizations.of(context).practiceSummaryQuestionsTitle),
      dividerIndent: 52,
      children: [
        for (final question in summary.questions)
          PracticeSummaryQuestionTile(
            question: question,
            scoring: summary.scoresInPoints ? summary.scoring : null,
          ),
      ],
    );
  }
}

/// What to do next. Reviewing the mistakes is the next step to suggest;
/// without mistakes, going back is.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.returnDestination,
    required this.onReviewMistakes,
    required this.onRetakeExam,
  });

  final PracticeSummaryReturnDestination returnDestination;

  /// Null hides the button, as when there are no mistakes to review.
  final VoidCallback? onReviewMistakes;

  /// Null hides the button, as when the summary isn't of an exam.
  final VoidCallback? onRetakeExam;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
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
          if (onReviewMistakes case final onReviewMistakes?)
            AppButton(
              key: PracticeSummaryPage.reviewMistakesButtonKey,
              onPressed: onReviewMistakes,
              child: Text(l10n.practiceSummaryReviewMistakes),
            ),
          if (onRetakeExam case final onRetakeExam?)
            AppButton(
              key: PracticeSummaryPage.retakeExamButtonKey,
              kind: AppButtonKind.secondary,
              onPressed: onRetakeExam,
              child: Text(l10n.practiceSummaryRetakeExam),
            ),
          AppButton(
            key: PracticeSummaryPage.returnButtonKey(returnDestination),
            kind: onReviewMistakes != null
                ? AppButtonKind.secondary
                : AppButtonKind.primary,
            onPressed: () => AppNavigator.pop(context),
            child: Text(returnDestination.label(l10n)),
          ),
        ],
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
