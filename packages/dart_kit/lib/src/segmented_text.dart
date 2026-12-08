import 'package:equatable/equatable.dart';

/// Text with some ranges set apart, such as the words a search matched.
final class SegmentedText extends Equatable {
  /// Creates [text] with [ranges], which must be in order, not overlap and lie
  /// within [text].
  SegmentedText(this.text, Iterable<StringRange> ranges)
    : ranges = List.unmodifiable(ranges) {
    var previousEnd = 0;
    for (final range in this.ranges) {
      if (range.start < previousEnd || range.end > text.length) {
        throw ArgumentError.value(
          ranges,
          'ranges',
          'Must be ordered, not overlap and lie within the text.',
        );
      }
      previousEnd = range.end;
    }
  }

  /// [text] with no ranges.
  const SegmentedText.plain(this.text) : ranges = const [];

  final String text;
  final List<StringRange> ranges;

  /// [text] cut into consecutive segments, each inside one of [ranges] or
  /// between them.
  List<({String text, bool inRange})> get segments {
    final segments = <({String text, bool inRange})>[];
    var position = 0;
    for (final range in ranges) {
      if (range.start > position) {
        segments.add((
          text: text.substring(position, range.start),
          inRange: false,
        ));
      }
      segments.add((
        text: text.substring(range.start, range.end),
        inRange: true,
      ));
      position = range.end;
    }
    if (position < text.length) {
      segments.add((text: text.substring(position), inRange: false));
    }
    return segments;
  }

  @override
  List<Object?> get props => [text, ranges];
}

/// The UTF-16 code units of a string from [start] (inclusive) to [end]
/// (exclusive), as `String.substring` takes them. Never empty.
final class StringRange extends Equatable {
  StringRange(this.start, this.end) {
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
