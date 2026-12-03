/// Turns what the user typed into an FTS5 `MATCH` expression, or null when
/// there is nothing worth searching for.
///
/// Typed text never reaches FTS5 as is: its query syntax treats `"`, `-`, `:`,
/// `*`, `(`, `^` and words like `NEAR`, `AND` and `OR` as operators, and a
/// stray one is a syntax error. Instead, the text is split into words the way
/// the `unicode61` tokenizer splits it (letters and digits; anything else
/// separates), and each word becomes a quoted prefix query. FTS5 requires
/// all of them (implicit AND), in any column and any order:
///
/// `Ley 16/1987` becomes `"Ley"* "16"* "1987"*`.
///
/// Case and accents are left alone: the tokenizer folds them on both sides.
/// A search of single characters only (`a`, `1 2`) returns null, because a
/// one-character prefix matches nearly every question.
String? fts5QueryFor(String text) {
  final words = [for (final match in _word.allMatches(text)) match.group(0)!];
  if (words.every((word) => word.length < 2)) {
    return null;
  }
  return words.map((word) => '"$word"*').join(' ');
}

/// What `unicode61` keeps as part of a token: letters (with their combining
/// marks) and digits.
final _word = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);
