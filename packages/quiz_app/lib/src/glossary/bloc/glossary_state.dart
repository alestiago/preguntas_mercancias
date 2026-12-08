part of 'glossary_bloc.dart';

enum GlossaryStatus {
  /// Nothing worth searching typed: the page lists every term.
  idle,
  searching,
  done,
  failure,
}

final class GlossaryState extends Equatable {
  GlossaryState({
    this.text = '',
    this.status = GlossaryStatus.idle,
    Iterable<GlossaryMatch> matches = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
  }) : matches = List.unmodifiable(matches);

  final String text;
  final GlossaryStatus status;

  /// The matches loaded so far, best first. While [status] is
  /// [GlossaryStatus.searching], those of the previous search.
  final List<GlossaryMatch> matches;

  final bool hasMore;
  final bool isLoadingMore;

  GlossaryState copyWith({
    String? text,
    GlossaryStatus? status,
    Iterable<GlossaryMatch>? matches,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return GlossaryState(
      text: text ?? this.text,
      status: status ?? this.status,
      matches: matches ?? this.matches,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [text, status, matches, hasMore, isLoadingMore];
}

/// A term the search found, with the matching words marked.
final class GlossaryMatch extends Equatable {
  const GlossaryMatch({
    required this.term,
    required this.name,
    required this.definition,
    this.alias,
  });

  final GlossaryTerm term;

  /// The term's name.
  final SegmentedText name;

  /// The definition, or the part of it around the matches when it is long.
  final SegmentedText definition;

  /// The alias the search matched, if any.
  final SegmentedText? alias;

  @override
  List<Object?> get props => [term, name, definition, alias];
}
