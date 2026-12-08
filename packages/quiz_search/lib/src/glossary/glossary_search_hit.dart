import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';

/// A glossary term that matched, with the matching words marked.
///
/// It names the term by id. The glossary (`Glossary.termOf`) gives the term
/// itself.
final class GlossarySearchHit extends Equatable {
  const GlossarySearchHit({
    required this.termId,
    required this.term,
    required this.definition,
    this.alias,
  });

  final String termId;

  /// The name of the term.
  final SegmentedText term;

  /// The definition, or the part of it around the matches when it is long.
  final SegmentedText definition;

  /// The alias that matched, when the query matched one, such as
  /// "enfermedad pulmonar obstructiva crónica" for EPOC.
  final SegmentedText? alias;

  @override
  List<Object?> get props => [termId, term, definition, alias];
}
