import '../text/spanish_text.dart';

/// A family of words that may make an answer more or less likely to be true.
final class WordMarker {
  const WordMarker({
    required this.id,
    required this.title,
    required this.words,
    this.phrases = const [],
  });

  final String id;
  final String title;

  /// Single words, folded like the output of [wordsOf].
  final Set<String> words;

  /// Phrases of several words, folded.
  final List<String> phrases;

  /// The words and phrases of this marker that [text] contains.
  Set<String> matchesIn(String text) {
    final textWords = wordsOf(text);
    final folded = ' ${textWords.join(' ')} ';
    return {
      ...textWords.where(words.contains),
      for (final phrase in phrases)
        if (folded.contains(' $phrase ')) phrase,
    };
  }
}

/// Words that admit no exception, which test writers are said to put in
/// wrong answers.
const absoluteMarker = WordMarker(
  id: 'absolute',
  title: 'Palabras absolutas',
  words: {
    'siempre', 'nunca', 'jamas', 'solo', 'solamente', 'unicamente', //
    'exclusivamente', 'nadie', 'totalmente', 'absolutamente', 'todos',
    'todas', 'ninguno', 'ninguna', 'cualquier', 'obligatoriamente',
  },
  phrases: [
    'en ningun caso',
    'en todo caso',
    'sin excepcion',
    'en cualquier caso',
  ],
);

/// Words that soften a statement, which test writers are said to put in
/// right answers.
const hedgeMarker = WordMarker(
  id: 'hedge',
  title: 'Palabras matizadas',
  words: {
    'puede', 'pueden', 'podra', 'podran', 'podria', 'podrian', //
    'generalmente', 'normalmente', 'habitualmente', 'frecuentemente',
    'suele', 'suelen', 'salvo', 'excepto', 'algunos', 'algunas',
    'ocasionalmente', 'posible', 'probable', 'principalmente',
  },
  phrases: [
    'a veces',
    'en general',
    'por lo general',
    'a menos que',
    'en principio',
  ],
);

/// How many word edits (insertions, deletions, substitutions) turn [a] into
/// [b].
int wordEditDistance(List<String> a, List<String> b) {
  var previous = List<int>.generate(b.length + 1, (index) => index);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final substitution = previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      final deletion = previous[j] + 1;
      final insertion = current[j - 1] + 1;
      current[j] = [
        substitution,
        deletion,
        insertion,
      ].reduce((best, cost) => cost < best ? cost : best);
    }
    previous = current;
  }
  return previous[b.length];
}

/// Whether two answers say almost the same thing: they differ by at most two
/// words, and by at most a quarter of the longer one.
bool areNearDuplicates(String a, String b) {
  final wordsA = wordsOf(a);
  final wordsB = wordsOf(b);
  final longest = wordsA.length > wordsB.length ? wordsA.length : wordsB.length;
  if (longest < 4) {
    return false;
  }
  final distance = wordEditDistance(wordsA, wordsB);
  return distance > 0 && distance <= 2 && distance <= longest / 4;
}

/// The share of words two texts have in common (Jaccard index of their word
/// sets), from 0 to 1.
double wordSimilarity(Set<String> a, Set<String> b) {
  if (a.isEmpty && b.isEmpty) {
    return 1;
  }
  final shared = a.where(b.contains).length;
  return shared / (a.length + b.length - shared);
}
