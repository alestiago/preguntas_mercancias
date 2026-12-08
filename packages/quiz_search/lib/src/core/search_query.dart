import 'package:equatable/equatable.dart';

import 'search_index.dart';

/// What the user typed, and which page of hits they want.
///
/// Every [SearchIndex] takes one: it ignores case and accents in [text],
/// treats operators as plain text, and an empty query matches nothing. A
/// search adds what is its own, such as the sections of `QuestionSearchQuery`.
abstract base class SearchQuery extends Equatable {
  SearchQuery({
    required this.text,
    this.limit = defaultLimit,
    this.offset = 0,
  }) {
    RangeError.checkValueInInterval(limit, 1, maxLimit, 'limit');
    RangeError.checkNotNegative(offset, 'offset');
  }

  static const defaultLimit = 50;
  static const maxLimit = 200;

  /// The text as typed.
  final String text;

  /// How many hits a page holds.
  final int limit;

  /// How many of the best hits to skip, to load the next page.
  final int offset;

  /// Whether there is nothing to search for.
  bool get isEmpty => text.trim().isEmpty;

  /// The same search, one page further.
  SearchQuery nextPage();

  @override
  List<Object?> get props => [text, limit, offset];
}
