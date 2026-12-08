import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';

/// A word or phrase of a question bank, with what it means.
///
/// Questions refer to terms by [id] (see `Question.promptTerms`). Its
/// [aliases] are the other ways a question may write it: the compiler finds
/// them in prompts, and search finds the term by them.
final class GlossaryTerm extends Equatable {
  /// Throws an [ArgumentError] if a required field or an alias is blank, if a
  /// form repeats, or if there is a [sourceUrl] without a [source] to name it.
  factory GlossaryTerm({
    required String id,
    required String term,
    required String definition,
    Iterable<String> aliases = const [],
    String? source,
    Uri? sourceUrl,
  }) {
    checkNotBlank(id, 'id');
    checkNotBlank(term, 'term');
    checkNotBlank(definition, 'definition');
    final normalizedAliases = List<String>.unmodifiable(aliases);
    final forms = {term};
    for (final alias in normalizedAliases) {
      checkNotBlank(alias, 'aliases');
      if (!forms.add(alias)) {
        throw ArgumentError.value(alias, 'aliases', 'Repeats a form.');
      }
    }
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
      aliases: normalizedAliases,
      source: source,
      sourceUrl: sourceUrl,
    );
  }

  const GlossaryTerm._({
    required this.id,
    required this.term,
    required this.definition,
    required this.aliases,
    required this.source,
    required this.sourceUrl,
  });

  /// Stable once released: it may end up in stored data and analytics.
  final String id;

  /// How the definition names the term, such as "EPOC".
  final String term;
  final String definition;

  /// Other ways a question may write [term], such as "enfermedad pulmonar
  /// obstructiva crónica" for EPOC.
  final List<String> aliases;

  /// Every way a question may write the term, starting with [term].
  List<String> get forms => [term, ...aliases];

  /// What supports the definition, such as a clinical guideline.
  final String? source;

  /// Where to read [source].
  final Uri? sourceUrl;

  @override
  List<Object?> get props => [id, term, definition, aliases, source, sourceUrl];
}
