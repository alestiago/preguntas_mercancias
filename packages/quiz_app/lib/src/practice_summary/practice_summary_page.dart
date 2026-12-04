import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/app_navigator.dart';
import '../practice/format_elapsed_time.dart';
import '../exam_attempts/exam_attempt_actions.dart';
import '../practice/practice_launch.dart';
import '../practice/practice_page.dart';
import '../practice/practice_question_policy.dart' show SessionQuestionStatus;
import '../practice/practice_summary.dart';
import '../practice/simulacro_origin.dart';
import '../practice/widgets/session_question_status_badge.dart';
import '../settings/bloc/settings_bloc.dart';

enum PracticeSummaryReturnDestination { home, answerHistory, search }

class PracticeSummaryPage extends StatelessWidget {
  const PracticeSummaryPage({
    super.key,
    required this.summary,
    required this.returnDestination,
    this.exam,
    this.origin = const SimulacroOrigin.officialExam(),
  });

  final PracticeSummary summary;
  final PracticeSummaryReturnDestination returnDestination;

  /// The exam this summary is the result of. When set, the page offers to
  /// retake it and to review its mistakes. Null for other sessions, or when
  /// the exam no longer exists.
  final ExamSpecification? exam;

  /// Where [exam]'s rules and questions came from. A retake keeps it.
  final SimulacroOrigin origin;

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
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: Text(localizations.practiceSummaryTitle)),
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
                  label: Text(localizations.practiceSummaryQuestionsTitle),
                  dividerIndent: 52,
                  children: [
                    for (final question in summary.questions)
                      _SummaryQuestionTile(question: question),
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
                        child: Text(
                          localizations.practiceSummaryReviewMistakes,
                        ),
                      ),
                    if (exam case final exam? when _questionsInBank.isNotEmpty)
                      AppButton(
                        key: const ValueKey('retake-exam-button'),
                        kind: AppButtonKind.secondary,
                        onPressed: () => _retakeExam(context, exam),
                        child: Text(localizations.practiceSummaryRetakeExam),
                      ),
                    AppButton(
                      key: ValueKey(returnDestination.buttonKey),
                      kind: _showsReviewMistakes
                          ? AppButtonKind.secondary
                          : AppButtonKind.primary,
                      onPressed: () => AppNavigator.pop(context),
                      child: Text(returnDestination.label(localizations)),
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
      QuestionPracticePage(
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
      QuestionPracticePage(
        launch: practiceLaunchFactory.simulacro(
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
    final localizations = AppLocalizations.of(context);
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
            localizations.scorePill(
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
            localizations.practiceSummaryElapsedTime(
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

class _SummaryQuestionTile extends StatelessWidget {
  const _SummaryQuestionTile({required this.question});

  final PracticeSummaryQuestion question;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final status = question.isCorrect
        ? SessionQuestionStatus.correct
        : question.isAnswered
        ? SessionQuestionStatus.incorrect
        : SessionQuestionStatus.unanswered;
    final code = switch (status) {
      SessionQuestionStatus.unanswered =>
        '${question.questionCode} · ${localizations.practiceSummaryUnanswered}',
      SessionQuestionStatus.incorrect ||
      SessionQuestionStatus.correct => question.questionCode,
    };
    // An exam may keep the results for this page, so it is the first place
    // where the person sees the right answer. A question that left the bank
    // has no text to show.
    final correctAnswerText = question.question?.correctAnswer.text;
    final showsCorrectAnswer =
        status != SessionQuestionStatus.correct && correctAnswerText != null;

    return AppListRow(
      key: ValueKey('summary-question-${question.questionCode}'),
      leading: SessionQuestionStatusBadge.summary(status: status),
      title: Text(
        question.question?.prompt ?? localizations.answerHistoryUnknownQuestion,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14.5),
      ),
      subtitle: Text(
        showsCorrectAnswer
            ? '$code\n${localizations.practiceSummaryCorrectAnswer(correctAnswerText)}'
            : code,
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

  String label(AppLocalizations localizations) => switch (this) {
    PracticeSummaryReturnDestination.home => localizations.backToHome,
    PracticeSummaryReturnDestination.answerHistory =>
      localizations.backToAnswerHistory,
    PracticeSummaryReturnDestination.search => localizations.backToSearch,
  };
}
