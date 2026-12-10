import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/widgets/highlighted_text_view.dart';
import '../bloc/glossary_bloc.dart';

/// A glossary term the search found, with the matching words marked in its
/// name, the alias that matched and its definition.
class GlossarySearchResultTile extends StatelessWidget {
  /// Finds the result for the term [termId] in tests.
  @visibleForTesting
  static ValueKey<String> resultKey(String termId) =>
      ValueKey('glossary-search-result-$termId');

  const GlossarySearchResultTile({
    super.key,
    required this.match,
    required this.onTap,
  });

  final GlossaryMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final alias = match.alias;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: AppListRow(
        key: GlossarySearchResultTile.resultKey(match.term.id),
        onTap: onTap,
        title: HighlightedTextView(match.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (alias != null)
              HighlightedTextView(
                _prefixed(
                  AppLocalizations.of(context).glossaryMatchedAlias,
                  alias,
                ),
                maxLines: 2,
              ),
            HighlightedTextView(match.definition, maxLines: 3),
          ],
        ),
      ),
    );
  }
}

/// [text] after [prefix], with its ranges moved along.
SegmentedText _prefixed(String prefix, SegmentedText text) {
  return SegmentedText('$prefix${text.text}', [
    for (final range in text.ranges)
      StringRange(range.start + prefix.length, range.end + prefix.length),
  ]);
}
