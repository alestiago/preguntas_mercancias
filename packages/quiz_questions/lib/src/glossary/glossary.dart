import 'dart:collection';

import 'package:equatable/equatable.dart';

import 'glossary_term.dart';

/// The terms of a question bank, by id.
final class Glossary extends Equatable {
  /// Throws an [ArgumentError] if two terms share an id.
  factory Glossary(Iterable<GlossaryTerm> terms) {
    final termsById = <String, GlossaryTerm>{};
    for (final term in terms) {
      if (termsById.containsKey(term.id)) {
        throw ArgumentError.value(
          term.id,
          'terms',
          'Contains duplicate term id ${term.id}.',
        );
      }
      termsById[term.id] = term;
    }
    return Glossary._(UnmodifiableMapView(termsById));
  }

  const Glossary._(this._termsById);

  /// A bank without a glossary: its questions have no terms.
  static const empty = Glossary._(<String, GlossaryTerm>{});

  final Map<String, GlossaryTerm> _termsById;

  /// In the order they were given.
  Iterable<GlossaryTerm> get terms => _termsById.values;

  /// Null if no term has [id].
  GlossaryTerm? termOf(String id) => _termsById[id];

  @override
  List<Object?> get props => [terms.toList()];
}
