import 'package:quiz_questions/question_ingestion.dart';

import 'labeled_records.dart';

/// A term as written in a bank's `glossary.txt`: the term, and the other ways
/// a question may write it.
final class GlossaryEntry {
  const GlossaryEntry({required this.term, this.aliases = const []});

  final GlossaryTerm term;

  /// Besides [GlossaryTerm.term], which also matches.
  final List<String> aliases;

  /// Every way a question may write the term, starting with the term itself.
  List<String> get forms => [term.term, ...aliases];
}

/// Reads a bank's `glossary.txt`, written in the same one-field-per-line
/// records as its questions:
///
/// ```text
/// ID: epoc
/// TERMINO: EPOC
/// ALIAS: enfermedad pulmonar obstructiva crónica
/// DEFINICION: …
/// FUENTE: …
/// FUENTE_URL: https://…
/// ```
///
/// A line without a label continues the previous field, as a new paragraph.
/// Lines starting with `#` are comments.
final class GlossaryTextParser {
  const GlossaryTextParser();

  /// Throws a [FormatException], naming the term, if a record is malformed or
  /// two records share an id.
  List<GlossaryEntry> parse(String source) {
    final entries = <GlossaryEntry>[];
    final ids = <String>{};
    final records = readLabeledRecords(
      source,
      labels: [for (final field in _Field.values) field.label],
      startLabel: _Field.id.label,
    );
    for (final record in records) {
      final entry = _entryFrom(record);
      if (!ids.add(entry.term.id)) {
        throw FormatException('Duplicate glossary id: ${entry.term.id}');
      }
      entries.add(entry);
    }
    return List.unmodifiable(entries);
  }

  GlossaryEntry _entryFrom(Map<String, String> record) {
    final id = record[_Field.id.label];
    FormatException invalid(String reason) =>
        FormatException('Invalid glossary term "$id": $reason');

    if (id == null || !_idPattern.hasMatch(id)) {
      throw invalid('ID must be snake_case.');
    }
    for (final field in [_Field.term, _Field.definition]) {
      if ((record[field.label] ?? '').isEmpty) {
        throw invalid('${field.label} is required.');
      }
    }

    final source = record[_Field.source.label];
    final rawUrl = record[_Field.sourceUrl.label];
    final sourceUrl = rawUrl == null ? null : Uri.tryParse(rawUrl);
    if (rawUrl != null) {
      if (source == null) {
        throw invalid('FUENTE_URL needs a FUENTE to name the link.');
      }
      if (sourceUrl == null ||
          sourceUrl.scheme != 'https' ||
          !sourceUrl.hasAuthority) {
        throw invalid('FUENTE_URL must be an https URL.');
      }
    }

    final term = GlossaryTerm(
      id: id,
      term: record[_Field.term.label]!,
      definition: record[_Field.definition.label]!,
      source: source,
      sourceUrl: sourceUrl,
    );
    final aliases = [
      for (final alias in (record[_Field.alias.label] ?? '').split('|'))
        if (alias.trim() case final trimmed when trimmed.isNotEmpty) trimmed,
    ];
    final forms = <String>{term.term};
    for (final alias in aliases) {
      if (!forms.add(alias)) {
        throw invalid('Repeated alias "$alias".');
      }
    }
    return GlossaryEntry(term: term, aliases: List.unmodifiable(aliases));
  }
}

enum _Field {
  id('ID'),
  term('TERMINO'),
  alias('ALIAS'),
  definition('DEFINICION'),
  source('FUENTE'),
  sourceUrl('FUENTE_URL');

  const _Field(this.label);

  final String label;
}

final _idPattern = RegExp(r'^[a-z0-9]+(?:_[a-z0-9]+)*$');
