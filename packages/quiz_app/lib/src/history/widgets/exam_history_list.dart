import 'package:flutter/material.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/exam_points_format.dart';
import '../../shared/exam_settings.dart';
import '../../shared/format_elapsed_time.dart';
import '../../shared/widgets/load_more_button.dart';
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
              AppSpacing.space16,
              AppLayout.pageHorizontalInset,
              AppSpacing.space24,
            ),
            sliver: SliverToBoxAdapter(
              child: ExamScoreTrend(scoreRatios: trend),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.pageHorizontalInset,
          ),
          sliver: SliverList.separated(
            itemCount: results.length,
            separatorBuilder: (context, _) => Padding(
              padding: const EdgeInsetsDirectional.only(start: 60),
              child: SizedBox(
                height: AppLayout.hairline,
                child: ColoredBox(color: UiKitTheme.of(context).colors.outline),
              ),
            ),
            itemBuilder: (context, index) {
              final result = results[index];
              return ExamHistoryTile(
                result: result,
                onTap: () => onResultSelected(result),
              );
            },
          ),
        ),
        if (hasMore)
          SliverToBoxAdapter(
            child: LoadMoreButton(
              key: const ValueKey('exam-history-load-more'),
              isLoading: isLoadingMore,
              onPressed: onLoadMore,
              label: Text(AppLocalizations.of(context).answerHistoryLoadMore),
            ),
          ),
      ],
    );
  }
}

/// One finished simulacro: when it ended, what it was, its score and the
/// time it took.
class ExamHistoryTile extends StatelessWidget {
  /// Finds the tile of the saved simulacro [id] in tests.
  static ValueKey<String> resultKey(int id) =>
      ValueKey('exam-history-result-$id');

  const ExamHistoryTile({super.key, required this.result, required this.onTap});

  final ExamResultRecord result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final finishedAt = result.finishedAt;

    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final percentage = (result.scoreRatio * 100).round();
    final passed = result.scoreRatio >= 0.5;

    return AppListRow(
      key: ExamHistoryTile.resultKey(result.id),
      onTap: onTap,
      leading: Container(
        width: 46,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: passed ? colors.accentContainer : colors.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$percentage %',
          style: theme.typography.label.copyWith(
            fontWeight: FontWeight.w600,
            color: passed ? colors.onAccentContainer : colors.onSurfaceMuted,
          ),
        ),
      ),
      title: Text(
        '${HistoryDateTimeFormat.date(context, finishedAt)}, '
        '${HistoryDateTimeFormat.time(context, finishedAt)}',
      ),
      subtitle: Text(
        '${describeExamResultSettings(l10n, result.settings)}'
        ' · ${formatElapsedTime(result.elapsedTime)}',
      ),
      trailing: Text(
        scoresInPoints(result.settings.scoring)
            ? '${ExamPointsFormat.total(l10n, result.points)}/'
                  '${ExamPointsFormat.total(l10n, result.maxPoints)}'
            : '${result.correctCount}/${result.questionCount}',
        semanticsLabel: describeExamResultScore(l10n, result),
      ),
    );
  }
}
