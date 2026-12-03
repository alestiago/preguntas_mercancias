import 'package:flutter/material.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../practice/format_elapsed_time.dart';
import '../exam_result_settings_view.dart';
import '../history_date_time_format.dart';
import 'exam_score_trend.dart';

class ExamHistoryList extends StatelessWidget {
  const ExamHistoryList({
    super.key,
    this.header,
    required this.results,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onResultSelected,
  });

  /// Above the list, such as the simulacro in progress.
  final Widget? header;

  final List<ExamResultRecord> results;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;
  final ValueChanged<ExamResultRecord> onResultSelected;

  /// How many of the latest simulacros the trend shows.
  static const _trendLength = 10;

  @override
  Widget build(BuildContext context) {
    // The latest official simulacros, oldest first: scores of other
    // settings aren't comparable (ADR 0008). One alone is no trend.
    final trend = [
      for (final result
          in results
              .where((result) => result.settings.isOfficialExam)
              .take(_trendLength)
              .toList()
              .reversed)
        result.scoreRatio,
    ];

    return CustomScrollView(
      slivers: [
        if (header case final header?) SliverToBoxAdapter(child: header),
        if (trend.length >= 2)
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppLayout.pageHorizontalInset,
              16,
              AppLayout.pageHorizontalInset,
              16,
            ),
            sliver: SliverToBoxAdapter(
              child: ExamScoreTrend(scoreRatios: trend),
            ),
          ),
        if (trend.length >= 2)
          const SliverToBoxAdapter(child: Divider(height: 1)),
        SliverList.separated(
          itemCount: results.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final result = results[index];
            return ExamHistoryTile(
              result: result,
              onTap: () => onResultSelected(result),
            );
          },
        ),
        if (hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: isLoadingMore
                    ? const AppLoadingIndicator()
                    : FilledButton.tonal(
                        key: const ValueKey('exam-history-load-more'),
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

/// One finished simulacro: when it ended, what it was, its score and the
/// time it took.
class ExamHistoryTile extends StatelessWidget {
  const ExamHistoryTile({super.key, required this.result, required this.onTap});

  final ExamResultRecord result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final finishedAt = result.finishedAt;

    return ListTile(
      key: ValueKey('exam-history-result-${result.id}'),
      onTap: onTap,
      leading: const Icon(Icons.fact_check_outlined),
      title: Text(
        '${HistoryDateTimeFormat.date(context, finishedAt)}, '
        '${HistoryDateTimeFormat.time(context, finishedAt)}',
        style: const TextStyle(fontWeight: AppTypography.emphasizedWeight),
      ),
      subtitle: Padding(
        padding: const EdgeInsetsDirectional.only(top: 4),
        child: Text(
          '${describeExamResultSettings(localizations, result.settings)}\n'
          '${localizations.scorePill(result.correctCount, result.questionCount, (result.scoreRatio * 100).round())}\n'
          '${localizations.practiceSummaryElapsedTime(formatElapsedTime(result.elapsedTime))}',
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
