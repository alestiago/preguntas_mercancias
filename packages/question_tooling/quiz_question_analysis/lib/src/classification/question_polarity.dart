import '../text/spanish_text.dart';

/// Whether a question asks for the true statement or for the false one.
enum QuestionPolarity {
  /// The key is the true statement, as in most questions.
  positive,

  /// The key is the false statement or the exception: "señale la INCORRECTA",
  /// "¿cuál no es…?", "todas son… excepto".
  negative,
}

/// What the wording of a prompt says about its polarity.
enum PolarityEvidence {
  /// No negation at all: positive.
  positive,

  /// A phrase that only negative questions use, such as "señale la opción
  /// incorrecta" or "es falso que".
  negative,

  /// A negation that may belong to the question ("¿cuál no es…?") or to its
  /// circumstances ("si no se ha pactado…"). Someone must read it.
  uncertain,
}

final _negativePatterns = [
  // "Señale la opción INCORRECTA", "la respuesta falsa", "es FALSO que".
  RegExp(r'\b(incorrect[ao]s?|erroneas?|falsa|falsas)\b\s*[:.?]?\s*$'),
  RegExp(
    r'\b(senal[ae]|indique|marque|seleccione)\b[^.?]*\b(incorrect[ao]s?|falsa|falso|erronea)\b',
  ),
  RegExp(
    r'\b(opcion|respuesta|afirmacion|enunciado)\s+(incorrecta|falsa|erronea)\b',
  ),
  RegExp(r'\bes (falso|incorrecto) que\b'),
  RegExp(r'\bexcepto\b\s*[:.?]?\s*$'),
  RegExp(
    r'\b(cual|cuales|que|senale|indique)\b[^.?]*\bno (es|son|esta|estan|corresponde|corresponden|constituye|constituyen|forma|forman|puede|pueden|se considera|se consideran|incluye|incluyen|debe|deben|tiene|tienen|figura|figuran|es necesario|requiere|exige)\b[^.?]*\??\s*$',
  ),
];
final _negationPattern = RegExp(
  r'\b(no|excepto|salvo|incorrect[ao]s?|fals[ao]s?|nunca)\b',
);

/// Reads the polarity of [prompt] from its wording alone.
PolarityEvidence polarityEvidenceOf(String prompt) {
  final folded = foldText(prompt).trim();
  if (_negativePatterns.any((pattern) => pattern.hasMatch(folded))) {
    return PolarityEvidence.negative;
  }
  if (_negationPattern.hasMatch(folded)) {
    return PolarityEvidence.uncertain;
  }
  return PolarityEvidence.positive;
}
