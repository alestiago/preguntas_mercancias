import 'package:equatable/equatable.dart';

/// What the user typed, and where to look.
final class QuestionSearchQuery extends Equatable {
  QuestionSearchQuery({
    required this.text,
    Set<String> sections = const {},
    this.limit = defaultLimit,
    this.offset = 0,
  }) : sections = Set.unmodifiable(sections) {
    RangeError.checkValueInInterval(limit, 1, maxLimit, 'limit');
    RangeError.checkNotNegative(offset, 'offset');
  }

  static const defaultLimit = 50;
  static const maxLimit = 200;

  /// The text as typed. Implementations ignore case and accents, and treat
  /// operators as plain text.
  final String text;

  /// The section codes to search in. Empty searches every section.
  final Set<String> sections;

  /// How many hits a page holds.
  final int limit;

  /// How many of the best hits to skip, to load the next page.
  final int offset;

  /// Whether there is nothing to search for.
  bool get isEmpty => text.trim().isEmpty;

  /// The page after this one.
  QuestionSearchQuery nextPage() {
    return QuestionSearchQuery(
      text: text,
      sections: sections,
      limit: limit,
      offset: offset + limit,
    );
  }

  @override
  List<Object?> get props => [text, sections, limit, offset];
}
