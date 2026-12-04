import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// Every question a search matched, to draw a simulacro from (ADR 0008).
@immutable
final class SearchedQuestions extends Equatable {
  SearchedQuestions({required this.text, required Iterable<Question> questions})
    : questions = List.unmodifiable(questions);

  /// The search as typed.
  final String text;

  /// Best match first.
  final List<Question> questions;

  @override
  List<Object?> get props => [text, questions];
}
