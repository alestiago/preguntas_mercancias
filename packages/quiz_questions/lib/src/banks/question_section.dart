import 'package:equatable/equatable.dart';

/// A group of questions in a bank.
final class QuestionSection extends Equatable {
  const QuestionSection({required this.code, this.title});

  /// Stored with the user's answers, so it must not change once released.
  final String code;

  /// A readable name, when there is one.
  final String? title;

  /// What to show the user.
  String get label => title ?? code;

  @override
  List<Object?> get props => [QuestionSection, code, title];
}
