import '../core/search_query.dart';

/// What the user typed to find a glossary term.
final class GlossarySearchQuery extends SearchQuery {
  GlossarySearchQuery({required super.text, super.limit, super.offset});

  @override
  GlossarySearchQuery nextPage() {
    return GlossarySearchQuery(
      text: text,
      limit: limit,
      offset: offset + limit,
    );
  }
}
