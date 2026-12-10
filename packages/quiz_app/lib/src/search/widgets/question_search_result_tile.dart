import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../bloc/question_search_bloc.dart';
import '../../shared/widgets/highlighted_text_view.dart';

/// One question the search found: its prompt with the matches marked, its
/// code and, when the search matched it, its legal reference.
class QuestionSearchResultTile extends StatelessWidget {
  /// Finds the result for the question [questionCode] in tests.
  static ValueKey<String> resultKey(String questionCode) =>
      ValueKey('question-search-result-$questionCode');

  const QuestionSearchResultTile({
    super.key,
    required this.match,
    required this.onTap,
  });

  final QuestionSearchMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reference = match.reference;

    final theme = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: AppListRow(
        key: QuestionSearchResultTile.resultKey(match.question.code),
        onTap: onTap,
        title: HighlightedTextView(
          match.prompt,
          maxLines: 4,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.space2),
            Text(match.question.code, style: theme.typography.code),
            if (reference != null) HighlightedTextView(reference, maxLines: 2),
          ],
        ),
      ),
    );
  }
}
