import '../core/search_query.dart';

/// What the user typed, and in which sections to look.
final class QuestionSearchQuery extends SearchQuery {
  QuestionSearchQuery({
    required super.text,
    Set<String> sections = const {},
    super.limit,
    super.offset,
  }) : sections = Set.unmodifiable(sections);

  /// The section codes to search in. Empty searches every section.
  final Set<String> sections;

  @override
  QuestionSearchQuery nextPage() {
    return QuestionSearchQuery(
      text: text,
      sections: sections,
      limit: limit,
      offset: offset + limit,
    );
  }

  @override
  List<Object?> get props => [...super.props, sections];
}
