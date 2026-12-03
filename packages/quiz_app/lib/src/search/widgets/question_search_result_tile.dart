import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../bloc/question_search_bloc.dart';
import 'highlighted_text_view.dart';

/// One question the search found: its prompt with the matches marked, its
/// code and, when the search matched it, its legal reference.
class QuestionSearchResultTile extends StatelessWidget {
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

    return ListTile(
      key: ValueKey('question-search-result-${match.question.code}'),
      onTap: onTap,
      title: HighlightedTextView(
        match.prompt,
        maxLines: 4,
        style: const TextStyle(fontWeight: AppTypography.emphasizedWeight),
      ),
      subtitle: Padding(
        padding: const EdgeInsetsDirectional.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(match.question.code),
            if (reference != null) HighlightedTextView(reference, maxLines: 2),
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
