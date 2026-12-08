import 'package:drift/drift.dart';

/// An FTS5 `MATCH` expression built from what the user typed. It is a type of
/// its own so that typed text can't reach `MATCH` as is.
///
/// Typed text never reaches FTS5 unchanged: its query syntax treats `"`, `-`,
/// `:`, `*`, `(`, `^` and words like `NEAR`, `AND` and `OR` as operators, and a
/// stray one is a syntax error. Instead, the text is split into words the way
/// the `unicode61` tokenizer splits it (letters and digits; anything else
/// separates), and each word becomes a quoted prefix query. FTS5 requires
/// all of them (implicit AND), in any column and any order:
///
/// `Ley 16/1987` becomes `"Ley"* "16"* "1987"*`.
///
/// Case and accents are left alone: the tokenizer folds them on both sides.
extension type const Fts5Match._(String expression) {
  /// The expression for [text], or null when there is nothing worth searching
  /// for: blank text, or single characters only (`a`, `1 2`), because a
  /// one-character prefix matches nearly every row.
  static Fts5Match? of(String text) {
    final words = [for (final match in _word.allMatches(text)) match.group(0)!];
    if (words.every((word) => word.length < 2)) {
      return null;
    }
    return Fts5Match._(words.map((word) => '"$word"*').join(' '));
  }

  /// The expression, to bind to the `?` after `MATCH`.
  Variable<String> get variable => Variable(expression);
}

/// What `unicode61` keeps as part of a token: letters (with their combining
/// marks) and digits.
final _word = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);
