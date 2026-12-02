import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/app_navigator.dart';
import '../practice/format_elapsed_time.dart';
import '../practice/practice_question_policy.dart';
import '../practice/practice_summary.dart';
import '../practice/widgets/session_question_status_badge.dart';

enum PracticeSummaryReturnDestination { home, answerHistory }

class PracticeSummaryPage extends StatelessWidget {
  const PracticeSummaryPage({
    super.key,
    required this.summary,
    required this.returnDestination,
  });

  final PracticeSummary summary;
  final PracticeSummaryReturnDestination returnDestination;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.practiceSummaryTitle)),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _SummaryHeader(summary: summary)),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppLayout.pageHorizontalInset,
                8,
                AppLayout.pageHorizontalInset,
                8,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(
                  localizations.practiceSummaryQuestionsTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: AppTypography.strongWeight),
                ),
              ),
            ),
            SliverList.separated(
              itemCount: summary.questions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final question = summary.questions[index];
                return _SummaryQuestionTile(
                  question: question,
                  selectedOption: summary.selectedOptionFor(question),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
                child: FilledButton(
                  key: ValueKey(returnDestination.buttonKey),
                  onPressed: () => AppNavigator.pop(context),
                  child: Text(returnDestination.label(localizations)),
                ),
              ),
            ),
          ],
        ),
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
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final scorePercentage = (summary.scoreRatio * 100).round();

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppLayout.pageHorizontalInset,
        24,
        AppLayout.pageHorizontalInset,
        16,
      ),
      child: Column(
        children: [
          Icon(
            summary.scoreRatio >= 0.5 ? Icons.emoji_events : Icons.flag,
            size: 48,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            localizations.scorePill(
              summary.correctQuestionCount,
              summary.totalQuestionCount,
              scorePercentage,
            ),
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: AppTypography.strongWeight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            localizations.practiceSummaryElapsedTime(
              formatElapsedTime(summary.elapsedTime),
            ),
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryQuestionTile extends StatelessWidget {
  const _SummaryQuestionTile({
    required this.question,
    required this.selectedOption,
  });

  final Question question;
  final QuestionOption? selectedOption;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final selectedOption = this.selectedOption;
    final status = practiceQuestionPolicy.sessionStatusFor(
      question,
      selectedOption,
    );

    return ListTile(
      key: ValueKey('summary-question-${question.code}'),
      leading: SessionQuestionStatusBadge.summary(status: status),
      title: Text(
        question.prompt,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: AppTypography.emphasizedWeight),
      ),
      // An exam may keep the results for this page, so it is the first place
      // where the person sees the right answer.
      subtitle: Text(switch (status) {
        SessionQuestionStatus.unanswered =>
          '${question.code} · ${localizations.practiceSummaryUnanswered}\n'
              '${localizations.practiceSummaryCorrectAnswer(question.correctAnswer.text)}',
        SessionQuestionStatus.incorrect =>
          '${question.code}\n'
              '${localizations.practiceSummaryCorrectAnswer(question.correctAnswer.text)}',
        SessionQuestionStatus.correct => question.code,
      }),
    );
  }
}

extension on PracticeSummaryReturnDestination {
  String get buttonKey => switch (this) {
    PracticeSummaryReturnDestination.home => 'back-to-home-button',
    PracticeSummaryReturnDestination.answerHistory =>
      'back-to-answer-history-button',
  };

  String label(AppLocalizations localizations) => switch (this) {
    PracticeSummaryReturnDestination.home => localizations.backToHome,
    PracticeSummaryReturnDestination.answerHistory =>
      localizations.backToAnswerHistory,
  };
}
