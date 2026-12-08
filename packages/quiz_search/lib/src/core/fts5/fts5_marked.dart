import 'package:dart_kit/dart_kit.dart';
import 'package:drift/drift.dart';

/// Text from FTS5's `highlight()` or `snippet()`, with its matches between
/// [start] and [end].
extension type const Fts5Marked(String marked) {
  /// Private-use characters that mark the matches. Bundled text never
  /// contains them.
  static const start = '\u{E000}';
  static const end = '\u{E001}';

  /// The text without its markers, with the marked ranges as its ranges.
  SegmentedText get segmentedText {
    final text = StringBuffer();
    final ranges = <StringRange>[];
    int? rangeStart;
    for (final character in marked.split('')) {
      if (character == start) {
        rangeStart ??= text.length;
      } else if (character == end) {
        if (rangeStart != null && text.length > rangeStart) {
          ranges.add(StringRange(rangeStart, text.length));
        }
        rangeStart = null;
      } else {
        text.write(character);
      }
    }
    if (rangeStart != null && text.length > rangeStart) {
      ranges.add(StringRange(rangeStart, text.length));
    }
    return SegmentedText(text.toString(), ranges);
  }

  /// Like [segmentedText], or null when nothing in it matched.
  SegmentedText? get matchedText =>
      marked.contains(start) ? segmentedText : null;

  /// The parts between each [separator], such as the aliases of a term.
  Iterable<Fts5Marked> split(String separator) {
    return marked.split(separator).map(Fts5Marked.new);
  }
}

/// Reads the result of `highlight()` and `snippet()` from a row.
extension Fts5QueryRow on QueryRow {
  /// The marked text in [column].
  Fts5Marked readMarked(String column) => Fts5Marked(read<String>(column));
}
