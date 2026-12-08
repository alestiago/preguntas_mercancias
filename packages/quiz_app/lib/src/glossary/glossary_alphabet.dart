import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// The terms that start with one letter.
final class GlossaryLetter extends Equatable {
  GlossaryLetter({required this.letter, required Iterable<GlossaryTerm> terms})
    : terms = List.unmodifiable(terms);

  /// "A" to "Z", with "Ñ" after "N", and "#" for terms that start with a
  /// digit or a symbol.
  final String letter;

  /// In alphabetical order.
  final List<GlossaryTerm> terms;

  @override
  List<Object?> get props => [letter, terms];
}

/// The terms of [glossary] in Spanish alphabetical order, grouped by their
/// first letter: accents and case don't count ("Úlcera" goes under U), and
/// "ñ" comes after "n".
List<GlossaryLetter> glossaryAlphabet(Glossary glossary) {
  final sorted = glossary.terms.toList()
    ..sort((first, second) {
      final byKey = _sortKey(first.term).compareTo(_sortKey(second.term));
      return byKey != 0 ? byKey : first.term.compareTo(second.term);
    });

  final letters = <GlossaryLetter>[];
  var terms = <GlossaryTerm>[];
  String? letter;
  for (final term in sorted) {
    final termLetter = _letterOf(term.term);
    if (termLetter != letter && terms.isNotEmpty) {
      letters.add(GlossaryLetter(letter: letter!, terms: terms));
      terms = [];
    }
    letter = termLetter;
    terms.add(term);
  }
  if (terms.isNotEmpty) {
    letters.add(GlossaryLetter(letter: letter!, terms: terms));
  }
  return letters;
}

String _letterOf(String term) {
  final folded = _fold(term.trim());
  final first = folded.isEmpty ? '' : folded[0];
  if (first == 'ñ') {
    return 'Ñ';
  }
  return RegExp('[a-z]').hasMatch(first) ? first.toUpperCase() : '#';
}

/// Sorts "ñ" after every other "n", and symbols and digits first.
String _sortKey(String term) => _fold(term.trim()).replaceAll('ñ', 'n~');

/// [text] in lower case, without accents but keeping "ñ".
String _fold(String text) {
  final buffer = StringBuffer();
  for (final character in text.toLowerCase().split('')) {
    buffer.write(_unaccented[character] ?? character);
  }
  return buffer.toString();
}

const _unaccented = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'ç': 'c',
};
