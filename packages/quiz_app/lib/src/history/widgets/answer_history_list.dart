import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/exam_settings.dart';
import '../../shared/format_elapsed_time.dart';
import '../../shared/widgets/load_more_button.dart';
import '../answer_history.dart';
import '../history_date_time_format.dart';
import 'answer_history_date_header.dart';

class AnswerHistoryList extends StatelessWidget {
  /// Finds the filter that shows only wrong answers in tests.
  static const onlyIncorrectFilterKey = ValueKey(
    'answer-history-only-incorrect-filter',
  );

  /// Finds the button that loads older answers in tests.
  @visibleForTesting
  static const loadMoreKey = ValueKey('answer-history-load-more');

  const AnswerHistoryList({
    super.key,
    required this.sections,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onQuestionSelected,
    this.onlyIncorrect = false,
    this.onOnlyIncorrectChanged,
    this.emptyMessage,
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

  /// Shown when [sections] is empty, usually a [Text]. Says that no loaded
  /// answer is incorrect without it.
  final Widget? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  key: AnswerHistoryList.onlyIncorrectFilterKey,
                  label: Text(l10n.answerHistoryOnlyIncorrect),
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
              message: emptyMessage ?? Text(l10n.answerHistoryNoIncorrect),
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
            child: LoadMoreButton(
              key: AnswerHistoryList.loadMoreKey,
              isLoading: isLoadingMore,
              onPressed: onLoadMore,
              label: Text(l10n.answerHistoryLoadMore),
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
    final l10n = AppLocalizations.of(context);
    final result = group.result;

    return ExpansionTile(
      key: ValueKey('answer-history-exam-${result.id}'),
      leading: const Icon(Icons.fact_check_outlined),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(
        l10n.answerHistoryExamGroupTitle(describeExamResultScore(l10n, result)),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${HistoryDateTimeFormat.time(context, result.finishedAt)} · '
        '${l10n.answerHistoryExamGroupAnswers(group.entries.length)} · '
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
    final l10n = AppLocalizations.of(context);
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
              ? l10n.correctAnswerFeedbackTitle
              : l10n.incorrectAnswerFeedbackTitle,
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
          question?.prompt ?? l10n.answerHistoryUnknownQuestion,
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
              l10n.answerHistorySelection(selectedAnswerText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
