import 'package:equatable/equatable.dart';

/// Something the user did that the apps count.
///
/// Every event the apps may send is in this file, so reviewing what is
/// collected means reading one file. Events carry no personal data: no names,
/// no free text the user typed, no device identifiers.
///
/// [name] and the keys of [properties] feed the provider's dashboards and
/// funnels: renaming one splits its history in two. Treat them like stored
/// data and never change them after a release (`analytics_event_test.dart`
/// pins them).
sealed class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();

  /// The event's name in the provider, in snake_case.
  String get name;

  /// Facts about the event, keyed in snake_case. Values are only [String],
  /// [num] or [bool], which every provider accepts; a fact that doesn't apply
  /// is left out rather than sent as null.
  Map<String, Object> get properties => const {};

  @override
  List<Object?> get props => [name, properties];
}

/// The user finished the onboarding.
final class OnboardingCompleted extends AnalyticsEvent {
  const OnboardingCompleted();

  @override
  String get name => 'onboarding_completed';
}

/// The user started a practice session that isn't an exam.
final class PracticeStarted extends AnalyticsEvent {
  const PracticeStarted({required this.mode, this.sectionCode});

  /// What kind of practice: `standard`, `review`, `pending`, `single_question`
  /// or `mistake_review`.
  final String mode;

  /// The section practised, or null for the whole bank.
  final String? sectionCode;

  @override
  String get name => 'practice_started';

  @override
  Map<String, Object> get properties => {
    'mode': mode,
    'section_code': ?sectionCode,
  };
}

/// The user started an exam ("simulacro" in the UI): the official one or one
/// of a preset.
final class ExamStarted extends AnalyticsEvent {
  const ExamStarted({required this.examId, required this.questionCount});

  /// The official exam's id, or the preset's (ADR 0008).
  final String examId;
  final int questionCount;

  @override
  String get name => 'exam_started';

  @override
  Map<String, Object> get properties => {
    'exam_id': examId,
    'question_count': questionCount,
  };
}

/// The user finished an exam and saw its result.
final class ExamFinished extends AnalyticsEvent {
  const ExamFinished({
    required this.examId,
    required this.questionCount,
    required this.correctAnswers,
    required this.passed,
  });

  /// The official exam's id, or the preset's (ADR 0008).
  final String examId;
  final int questionCount;
  final int correctAnswers;
  final bool passed;

  @override
  String get name => 'exam_finished';

  @override
  Map<String, Object> get properties => {
    'exam_id': examId,
    'question_count': questionCount,
    'correct_answers': correctAnswers,
    'passed': passed,
  };
}
