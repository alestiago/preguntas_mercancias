import 'package:flutter/material.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:ui_kit/ui_kit.dart';

/// [text] with its highlighted parts in bold on a tinted background.
///
/// Kept in the app rather than `ui_kit`: search is its only use, and a
/// `ui_kit` component takes widgets, not text (ADR 0006).
class HighlightedTextView extends StatelessWidget {
  const HighlightedTextView(this.text, {super.key, this.style, this.maxLines});

  final HighlightedText text;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final highlightStyle = TextStyle(
      fontWeight: AppTypography.strongWeight,
      color: colorScheme.onSecondaryContainer,
      backgroundColor: colorScheme.secondaryContainer,
    );

    return Text.rich(
      TextSpan(
        children: [
          for (final part in text.parts)
            TextSpan(
              text: part.text,
              style: part.isHighlighted ? highlightStyle : null,
            ),
        ],
      ),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
