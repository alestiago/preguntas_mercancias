import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../practice/format_elapsed_time.dart';
import '../bloc/answer_history_bloc.dart';
import '../history_date_time_format.dart';
import 'answer_history_date_header.dart';

class AnswerHistoryList extends StatelessWidget {
  const AnswerHistoryList({
    super.key,
    required this.sections,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onQuestionSelected,
    this.onlyIncorrect = false,
    this.onOnlyIncorrectChanged,
  });

  final List<AnswerHistorySection> sections;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;
  final ValueChanged<Question> onQuestionSelected;

  /// Whether only incorrect answers are shown.
  final bool onlyIncorrect;

  /// Turns the "Solo falladas" filter on or off. No filter without it.
  final ValueChanged<bool>? onOnlyIncorrectChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final onOnlyIncorrectChanged = this.onOnlyIncorrectChanged;

    return CustomScrollView(
      slivers: [
        if (onOnlyIncorrectChanged != null)
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppLayout.pageHorizontalInset,
              12,
              AppLayout.pageHorizontalInset,
              12,
            ),
            sliver: SliverToBoxAdapter(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilterChip(
                  key: const ValueKey('answer-history-only-incorrect-filter'),
                  label: Text(localizations.answerHistoryOnlyIncorrect),
                  selected: onlyIncorrect,
                  onSelected: onOnlyIncorrectChanged,
                ),
              ),
            ),
          ),
        if (sections.isEmpty)
          SliverToBoxAdapter(
            child: AppMessagePanel(
              icon: const Icon(Icons.check_circle_outline),
              message: Text(localizations.answerHistoryNoIncorrect),
            ),
          ),
        for (final section in sections)
          SliverStickyHeader(
            header: AnswerHistoryDateHeader(section: section),
            sliver: _AnswerHistoryItems(
              items: section.items,
              onQuestionSelected: onQuestionSelected,
            ),
          ),
        if (hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: isLoadingMore
                    ? const AppLoadingIndicator()
                    : AppButton(
                        kind: AppButtonKind.secondary,
                        key: const ValueKey('answer-history-load-more'),
                        onPressed: onLoadMore,
                        child: Text(
                          AppLocalizations.of(context).answerHistoryLoadMore,
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AnswerHistoryItems extends StatelessWidget {
  const _AnswerHistoryItems({
    required this.items,
    required this.onQuestionSelected,
  });

  final List<AnswerHistoryItem> items;
  final ValueChanged<Question> onQuestionSelected;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: items.length,
      separatorBuilder: (context, _) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppLayout.pageHorizontalInset + 44,
          end: AppLayout.pageHorizontalInset,
        ),
        child: SizedBox(
          height: AppLayout.hairline,
          child: ColoredBox(color: UiKitTheme.of(context).colors.outline),
        ),
      ),
      itemBuilder: (context, index) => switch (items[index]) {
        final AnswerHistoryEntry entry => _entryTile(entry),
        final AnswerHistoryExamGroup group => _ExamGroupTile(
          group: group,
          entryTile: _entryTile,
        ),
      },
    );
  }

  Widget _entryTile(AnswerHistoryEntry entry) {
    final question = entry.question;
    return _AnswerHistoryTile(
      answer: entry.answer,
      question: question,
      onTap: question == null ? null : () => onQuestionSelected(question),
    );
  }
}

/// A finished simulacro's answers, folded behind its score.
class _ExamGroupTile extends StatelessWidget {
  const _ExamGroupTile({required this.group, required this.entryTile});

  final AnswerHistoryExamGroup group;
  final Widget Function(AnswerHistoryEntry entry) entryTile;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final result = group.result;

    return ExpansionTile(
      key: ValueKey('answer-history-exam-${result.id}'),
      leading: const Icon(Icons.fact_check_outlined),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(
        localizations.answerHistoryExamGroupTitle(
          localizations.scorePill(
            result.correctCount,
            result.questionCount,
            (result.scoreRatio * 100).round(),
          ),
        ),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${HistoryDateTimeFormat.time(context, result.finishedAt)} · '
        '${localizations.answerHistoryExamGroupAnswers(group.entries.length)} · '
        '${formatElapsedTime(result.elapsedTime)}',
      ),
      children: [
        for (final entry in group.entries) ...[
          const Divider(height: 1),
          entryTile(entry),
        ],
      ],
    );
  }
}

class _AnswerHistoryTile extends StatelessWidget {
  const _AnswerHistoryTile({
    required this.answer,
    required this.question,
    required this.onTap,
  });

  final QuestionAnswerRecord answer;
  final Question? question;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final selectedAnswerText =
        question?.answerForOrNull(answer.selectedOption)?.text ??
        answer.selectedOption.code;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: AppListRow(
        onTap: onTap,
        leading: AppStatusBadge(
          semanticLabel: answer.isCorrect
              ? localizations.correctAnswerFeedbackTitle
              : localizations.incorrectAnswerFeedbackTitle,
          style: AppStatusBadgeStyle(
            color: answer.isCorrect ? colors.correct : colors.incorrect,
            backgroundColor: answer.isCorrect
                ? colors.correctContainer
                : colors.incorrectContainer,
            radius: 15,
            iconSize: 17,
          ),
          child: Icon(answer.isCorrect ? Icons.check : Icons.close),
        ),
        title: Text(
          question?.prompt ?? localizations.answerHistoryUnknownQuestion,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14.5),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${answer.questionCode} · ${HistoryDateTimeFormat.time(context, answer.answeredAt)}',
            ),
            Text(
              localizations.answerHistorySelection(selectedAnswerText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
