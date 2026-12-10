import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../answer_history.dart';
import '../history_date_time_format.dart';

class AnswerHistoryDateHeader extends StatelessWidget {
  /// Finds the header of the day written as [formattedDate] in tests.
  @visibleForTesting
  static ValueKey<String> headerKey(String formattedDate) =>
      ValueKey('answer-history-date-header-$formattedDate');

  const AnswerHistoryDateHeader({super.key, required this.section});

  final AnswerHistorySection section;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final formattedDate = HistoryDateTimeFormat.date(context, section.date);
    final style = theme.typography.label.copyWith(color: colors.onSurfaceMuted);

    return DecoratedBox(
      key: AnswerHistoryDateHeader.headerKey(formattedDate),
      decoration: BoxDecoration(color: colors.background),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppLayout.pageHorizontalInset,
            AppSpacing.space16,
            AppLayout.pageHorizontalInset,
            AppSpacing.space4,
          ),
          child: Row(
            children: [
              Expanded(child: Text(formattedDate, style: style)),
              Text('${section.entries.length}', style: style),
            ],
          ),
        ),
      ),
    );
  }
}
