import 'package:json_schema_builder/json_schema_builder.dart';

import '../glossary/glossary.dart';
import '../glossary/glossary_term.dart';
import 'json_boundary.dart';

const _nonBlankPattern = r'\S';

/// The keys of a compiled glossary. They are its format: changing one breaks
/// the glossaries until they are regenerated.
abstract final class _GlossaryKeys {
  static const terms = 'terms';
}

/// The keys of a term, in [_GlossaryKeys.terms].
abstract final class _TermKeys {
  static const id = 'id';
  static const term = 'term';
  static const definition = 'definition';
  static const aliases = 'aliases';
  static const source = 'source';
  static const sourceUrl = 'sourceUrl';
}

/// Validates and maps a compiled glossary at the JSON ingestion boundary.
abstract final class GlossaryJsonCodec {
  /// Throws a [FormatException] if [json] isn't a valid glossary.
  static Future<Glossary> decode(Object? json) async {
    if (json is! Map<String, Object?>) {
      throw const FormatException('Expected a glossary object.');
    }
    await throwIfInvalid(_glossarySchema, json);

    final rawTerms = (json[_GlossaryKeys.terms]! as List<Object?>)
        .cast<Map<String, Object?>>();
    // The schema can't check that ids are unique.
    return withFormatExceptions(() => Glossary(rawTerms.map(_decodeTerm)));
  }

  static Map<String, Object?> encode(Glossary glossary) {
    return {_GlossaryKeys.terms: glossary.terms.map(_encodeTerm).toList()};
  }

  static GlossaryTerm _decodeTerm(Map<String, Object?> json) {
    final sourceUrl = json[_TermKeys.sourceUrl] as String?;
    return GlossaryTerm(
      id: json[_TermKeys.id]! as String,
      term: json[_TermKeys.term]! as String,
      definition: json[_TermKeys.definition]! as String,
      aliases: (json[_TermKeys.aliases] as List<Object?>? ?? const [])
          .cast<String>(),
      source: json[_TermKeys.source] as String?,
      sourceUrl: sourceUrl == null ? null : Uri.parse(sourceUrl),
    );
  }

  static Map<String, Object?> _encodeTerm(GlossaryTerm term) {
    return {
      _TermKeys.id: term.id,
      _TermKeys.term: term.term,
      if (term.aliases.isNotEmpty) _TermKeys.aliases: term.aliases,
      _TermKeys.definition: term.definition,
      _TermKeys.source: ?term.source,
      _TermKeys.sourceUrl: ?term.sourceUrl?.toString(),
    };
  }
}

final Schema _termSchema = S.object(
  required: [_TermKeys.id, _TermKeys.term, _TermKeys.definition],
  additionalProperties: false,
  properties: {
    _TermKeys.id: S.string(pattern: _nonBlankPattern),
    _TermKeys.term: S.string(pattern: _nonBlankPattern),
    _TermKeys.aliases: S.list(items: S.string(pattern: _nonBlankPattern)),
    _TermKeys.definition: S.string(pattern: _nonBlankPattern),
    _TermKeys.source: S.string(pattern: _nonBlankPattern),
    _TermKeys.sourceUrl: S.string(pattern: r'^https://\S+$'),
  },
);

final Schema _glossarySchema = S.object(
  required: [_GlossaryKeys.terms],
  additionalProperties: false,
  properties: {_GlossaryKeys.terms: S.list(items: _termSchema)},
);
