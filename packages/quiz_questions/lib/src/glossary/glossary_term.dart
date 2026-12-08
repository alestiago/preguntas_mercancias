import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';

/// A word or phrase of a question bank, with what it means.
///
/// Questions refer to terms by [id] (see `Question.promptTerms`). How a
/// question may write a term, its aliases, only matters when compiling the
/// bank, so it is not part of the term.
final class GlossaryTerm extends Equatable {
  /// Throws an [ArgumentError] if a required field is blank, or if there is a
  /// [sourceUrl] without a [source] to name it.
  factory GlossaryTerm({
    required String id,
    required String term,
    required String definition,
    String? source,
    Uri? sourceUrl,
  }) {
    checkNotBlank(id, 'id');
    checkNotBlank(term, 'term');
    checkNotBlank(definition, 'definition');
    if (source != null) {
      checkNotBlank(source, 'source');
    }
    if (sourceUrl != null && source == null) {
      throw ArgumentError.value(
        sourceUrl,
        'sourceUrl',
        'Needs a source to name the link.',
      );
    }
    return GlossaryTerm._(
      id: id,
      term: term,
      definition: definition,
      source: source,
      sourceUrl: sourceUrl,
    );
  }

  const GlossaryTerm._({
    required this.id,
    required this.term,
    required this.definition,
    required this.source,
    required this.sourceUrl,
  });

  /// Stable once released: it may end up in stored data and analytics.
  final String id;

  /// How the definition names the term, such as "EPOC".
  final String term;
  final String definition;

  /// What supports the definition, such as a clinical guideline.
  final String? source;

  /// Where to read [source].
  final Uri? sourceUrl;

  @override
  List<Object?> get props => [id, term, definition, source, sourceUrl];
}
