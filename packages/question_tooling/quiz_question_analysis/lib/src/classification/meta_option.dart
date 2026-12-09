import '../text/spanish_text.dart';

/// An answer that talks about the other answers instead of the question.
enum MetaOption {
  /// "Todas las respuestas son correctas", "Todas las anteriores"…
  allCorrect,

  /// "Ninguna respuesta es correcta", "Todas son incorrectas"…
  noneCorrect,

  /// "Las respuestas A y B son correctas"…
  combination,
}

// Words that a meta option may contain besides its first word. An answer with
// any other word says something of its own, like "Todos los vehículos
// pesados", so it is not a meta option.
const _metaVocabulary = {
  'las', 'los', 'la', 'el', 'respuestas', 'respuesta', 'repuestas', //
  'opciones', 'opcion', 'anteriores', 'anterior', 'son', 'con', 'es', 'de',
  'en', 'ellas', 'ellos', 'correctas', 'correcta', 'ciertas', 'cierta',
  'verdaderas', 'verdadera', 'validas', 'valida', 'incorrectas', 'falsas',
  'indicadas', 'indicados', 'citadas', 'citados', 'mencionadas',
  'mencionados', 'tres', 'cuatro', 'casos', 'supuestos',
};
const _allWords = {'todas', 'todos', 'cualquiera', 'ambas', 'ambos'};
const _noneWords = {'ninguna', 'ninguno'};
const _negativeWords = {'incorrectas', 'falsas'};

final _combinationPattern = RegExp(
  r'(^|\b(respuestas?|opciones?|apartados?)\s+)[abcd]\)?(\s*,\s*[abcd]\)?)*'
  r'\s+y\s+[abcd]\)?(\s|\.|,|$)',
);
final _threeOptionsPattern = RegExp(
  r'^las tres (respuestas|opciones|anteriores)',
);

/// The kind of meta option [answerText] is, or null for an ordinary answer.
MetaOption? metaOptionOf(String answerText) {
  final folded = foldText(answerText).trim();
  if (_combinationPattern.hasMatch(folded)) {
    return MetaOption.combination;
  }
  final words = wordsOf(answerText);
  if (words.isEmpty) {
    return null;
  }
  final rest = words.skip(1);
  if (!rest.every(_metaVocabulary.contains)) {
    return null;
  }
  final first = words.first;
  if (_noneWords.contains(first)) {
    return MetaOption.noneCorrect;
  }
  if (_allWords.contains(first) || _threeOptionsPattern.hasMatch(folded)) {
    return rest.any(_negativeWords.contains)
        ? MetaOption.noneCorrect
        : MetaOption.allCorrect;
  }
  return null;
}
