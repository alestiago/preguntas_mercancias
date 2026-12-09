import 'package:flutter/widgets.dart';

/// A finding about the question bank that helps the user study or answer.
///
/// Every tip comes from measuring the bank (`quiz_question_analysis`) and
/// says what it rests on in [evidence]. A pattern the data doesn't support is
/// a [StudyTipKind.myth]: telling the user it doesn't work is a tip too.
///
/// Its text is ready to show: each app builds its tips under its own
/// localizations (`QuizAppConfiguration.studyTips`).
@immutable
final class StudyTip {
  const StudyTip({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.evidence,
    required this.illustration,
  });

  /// Stable, such as `all_correct_option`. Once the app remembers which tips a
  /// user has seen, it is stored data: never rename or reuse one.
  final String id;
  final StudyTipKind kind;
  final String title;

  /// Markdown, such as `**2 de cada 3**` for a part in bold.
  final String body;

  /// What the tip rests on, in one sentence, such as "64 % de 401 preguntas
  /// oficiales". Markdown.
  final String evidence;

  /// Shown above the text, scaled to fit. Screen readers skip it: the text
  /// says everything.
  final Widget illustration;
}

/// What kind of finding a [StudyTip] is.
enum StudyTipKind {
  /// A pattern of the answers that holds in the bank, for when the user is
  /// unsure.
  trick,

  /// A popular pattern that the bank does not support.
  myth,

  /// Something about the content, such as the laws most asked about.
  fact,
}
