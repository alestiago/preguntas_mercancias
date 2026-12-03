import 'package:equatable/equatable.dart';

/// Text with some ranges marked, such as the words a search matched.
final class HighlightedText extends Equatable {
  /// Creates [text] with [highlights], which must be in order, not overlap,
  /// not be empty and lie within [text].
  HighlightedText(this.text, Iterable<TextHighlight> highlights)
    : highlights = List.unmodifiable(highlights) {
    var previousEnd = 0;
    for (final highlight in this.highlights) {
      if (highlight.start < previousEnd || highlight.end > text.length) {
        throw ArgumentError.value(
          highlights,
          'highlights',
          'Must be ordered, not overlap and lie within the text.',
        );
      }
      previousEnd = highlight.end;
    }
  }

  /// [text] with nothing marked.
  const HighlightedText.plain(this.text) : highlights = const [];

  final String text;
  final List<TextHighlight> highlights;

  /// [text] cut into consecutive parts, each marked or not, to draw it.
  List<({String text, bool isHighlighted})> get parts {
    final parts = <({String text, bool isHighlighted})>[];
    var position = 0;
    for (final highlight in highlights) {
      if (highlight.start > position) {
        parts.add((
          text: text.substring(position, highlight.start),
          isHighlighted: false,
        ));
      }
      parts.add((
        text: text.substring(highlight.start, highlight.end),
        isHighlighted: true,
      ));
      position = highlight.end;
    }
    if (position < text.length) {
      parts.add((text: text.substring(position), isHighlighted: false));
    }
    return parts;
  }

  @override
  List<Object?> get props => [text, highlights];
}

/// The characters from [start] (inclusive) to [end] (exclusive) of a text.
final class TextHighlight extends Equatable {
  TextHighlight(this.start, this.end) {
    RangeError.checkNotNegative(start, 'start');
    if (end <= start) {
      throw RangeError.range(end, start + 1, null, 'end');
    }
  }

  final int start;
  final int end;

  @override
  List<Object?> get props => [start, end];
}
