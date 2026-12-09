/// Text helpers for Spanish question text.
library;

final _wordPattern = RegExp(r'[\p{L}\p{N}]+', unicode: true);

const _accents = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'à': 'a',
  'è': 'e',
  'ì': 'i',
  'ò': 'o',
  'ù': 'u',
};

/// [text] in lowercase and without accents, so patterns can match "Según" and
/// "segun" alike. Keeps "ñ" and every other character, so lengths and offsets
/// stay comparable.
String foldText(String text) {
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final character = String.fromCharCode(rune);
    buffer.write(_accents[character] ?? character);
  }
  return buffer.toString();
}

/// The words of [text], folded with [foldText], without punctuation.
List<String> wordsOf(String text) => [
  for (final match in _wordPattern.allMatches(foldText(text))) match[0]!,
];

/// The words of [text] that carry meaning: not in [spanishStopWords] and at
/// least three letters long.
Set<String> contentWordsOf(String text) => {
  for (final word in wordsOf(text))
    if (word.length >= 3 && !spanishStopWords.contains(word)) word,
};

/// Words too common in Spanish to say anything about a text. Folded, like the
/// output of [wordsOf].
const spanishStopWords = {
  'a', 'al', 'algo', 'ante', 'aquel', 'aquella', 'asi', 'cada', 'como', //
  'con', 'cual', 'cuales', 'cuando', 'de', 'del', 'desde', 'donde', 'dos',
  'el', 'ella', 'ellas', 'ellos', 'en', 'entre', 'era', 'es', 'esa', 'ese',
  'eso', 'esta', 'estan', 'este', 'esto', 'estos', 'estas', 'fue', 'ha',
  'han', 'hasta', 'hay', 'la', 'las', 'le', 'les', 'lo', 'los', 'mas', 'me',
  'mismo', 'misma', 'muy', 'ni', 'no', 'o', 'otra', 'otro', 'otras', 'otros',
  'para', 'pero', 'por', 'que', 'quien', 'se', 'sea', 'segun', 'ser', 'si',
  'sin', 'sobre', 'son', 'su', 'sus', 'tambien', 'tiene', 'tienen', 'todo',
  'u', 'un', 'una', 'unas', 'uno', 'unos', 'y', 'ya', 'debe', 'deben', 'puede',
  'pueden', 'dicha', 'dicho', 'dichas', 'dichos', 'siguiente', 'siguientes',
  'respuesta', 'respuestas', 'opcion', 'correcta', 'correcto', 'senale',
  'indique', 'cierta', 'cierto',
};
