import 'package:flutter/material.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:ui_kit/ui_kit.dart';

/// [text] with its ranges highlighted: bold on a tinted background.
///
/// Kept in the app rather than `ui_kit`: only search results use it (questions
/// and glossary terms), and a `ui_kit` component takes widgets, not text
/// (ADR 0006).
class HighlightedTextView extends StatelessWidget {
  const HighlightedTextView(this.text, {super.key, this.style, this.maxLines});

  final SegmentedText text;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final highlightStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
      backgroundColor: colors.reviewContainer,
    );

    return Text.rich(
      TextSpan(
        children: [
          for (final segment in text.segments)
            TextSpan(
              text: segment.text,
              style: segment.inRange ? highlightStyle : null,
            ),
        ],
      ),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
