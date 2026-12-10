import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import 'practice_session_configuration.dart';
import 'session_answers.dart';

const practiceQuestionPolicy = PracticeQuestionPolicy();

enum LifetimeQuestionStatus { unanswered, needsReview, mastered }

enum SessionQuestionStatus { unanswered, correct, incorrect }

final class PracticeQuestionSummary extends Equatable {
  factory PracticeQuestionSummary({
    required int totalCount,
    required int masteredCount,
    required int needsReviewCount,
    required int unansweredCount,
    required Map<String, int> unansweredCountsBySection,
  }) {
    if (totalCount < 0 ||
        masteredCount < 0 ||
        needsReviewCount < 0 ||
        unansweredCount < 0 ||
        unansweredCountsBySection.values.any((count) => count < 0) ||
        totalCount != masteredCount + needsReviewCount + unansweredCount ||
        unansweredCount !=
            unansweredCountsBySection.values.fold(
              0,
              (sum, count) => sum + count,
            )) {
      throw ArgumentError('Question summary counts are inconsistent.');
    }

    return PracticeQuestionSummary._(
      totalCount: totalCount,
      masteredCount: masteredCount,
      needsReviewCount: needsReviewCount,
      unansweredCount: unansweredCount,
      unansweredCountsBySection: Map.unmodifiable(unansweredCountsBySection),
    );
  }

  const PracticeQuestionSummary._({
    required this.totalCount,
    required this.masteredCount,
    required this.needsReviewCount,
    required this.unansweredCount,
    required this.unansweredCountsBySection,
  });

  final int totalCount;
  final int masteredCount;
  final int needsReviewCount;
  final int unansweredCount;
  final Map<String, int> unansweredCountsBySection;

  @override
  List<Object?> get props => [
    totalCount,
    masteredCount,
    needsReviewCount,
    unansweredCount,
    unansweredCountsBySection,
  ];
}

final class PracticeQuestionPolicy {
  const PracticeQuestionPolicy();

  LifetimeQuestionStatus lifetimeStatusFor(
    Question question,
    QuestionProgressSnapshot progressSnapshot,
  ) {
    final progress = progressSnapshot.progressFor(question.code);
    if (progress == null) {
      return LifetimeQuestionStatus.unanswered;
    }

    return progress.correctAttempts > 0
        ? LifetimeQuestionStatus.mastered
        : LifetimeQuestionStatus.needsReview;
  }

  SessionQuestionStatus sessionStatusFor(
    Question question,
    QuestionOption? selectedOption,
  ) {
    if (selectedOption == null) {
      return SessionQuestionStatus.unanswered;
    }

    return question.isCorrect(selectedOption)
        ? SessionQuestionStatus.correct
        : SessionQuestionStatus.incorrect;
  }

  /// Whether [question] still belongs in a [mode] session.
  ///
  /// Review and pending modes ask lifetime progress. Mistake review asks only
  /// [sessionAnswers]: a question stays until it is answered correctly in the
  /// session, even if it was right once before (ADR 0002 keeps that mastery).
  bool isEligible({
    required Question question,
    required PracticeMode mode,
    required QuestionProgressSnapshot progressSnapshot,
    SessionAnswers sessionAnswers = const SessionAnswers.empty(),
  }) {
    final status = lifetimeStatusFor(question, progressSnapshot);

    return switch (mode) {
      PracticeMode.review => status == LifetimeQuestionStatus.needsReview,
      PracticeMode.pending => status == LifetimeQuestionStatus.unanswered,
      PracticeMode.mistakeReview =>
        sessionAnswers.selectedOptionFor(question) != question.correctOption,
      PracticeMode.standard ||
      PracticeMode.exam ||
      PracticeMode.singleQuestion => true,
    };
  }

  /// Finds the next eligible question with one circular scan.
  ///
  /// The scan starts after [currentIndex] and may wrap back to that index. This
  /// supports a one-question review retry without repeatedly searching the
  /// question list for the indices of already-filtered objects.
  int? nextEligibleIndex({
    required List<Question> questions,
    required int currentIndex,
    required PracticeMode mode,
    required QuestionProgressSnapshot progressSnapshot,
    SessionAnswers sessionAnswers = const SessionAnswers.empty(),
  }) {
    if (questions.isEmpty) {
      return null;
    }
    if (currentIndex < 0 || currentIndex >= questions.length) {
      throw RangeError.index(currentIndex, questions, 'currentIndex');
    }

    for (var offset = 1; offset <= questions.length; offset += 1) {
      final index = (currentIndex + offset) % questions.length;
      if (isEligible(
        question: questions[index],
        mode: mode,
        progressSnapshot: progressSnapshot,
        sessionAnswers: sessionAnswers,
      )) {
        return index;
      }
    }

    return null;
  }

  List<Question> selectEligible({
    required Iterable<Question> questions,
    required PracticeMode mode,
    required QuestionProgressSnapshot progressSnapshot,
    SessionAnswers sessionAnswers = const SessionAnswers.empty(),
    String? section,
    Set<String> excludedQuestionCodes = const {},
    int? limit,
  }) {
    assert(limit == null || limit >= 0);

    final eligibleQuestions = _eligibleQuestions(
      questions: questions,
      mode: mode,
      progressSnapshot: progressSnapshot,
      sessionAnswers: sessionAnswers,
      section: section,
      excludedQuestionCodes: excludedQuestionCodes,
    );

    return List<Question>.unmodifiable(
      limit == null ? eligibleQuestions : eligibleQuestions.take(limit),
    );
  }

  Iterable<Question> _eligibleQuestions({
    required Iterable<Question> questions,
    required PracticeMode mode,
    required QuestionProgressSnapshot progressSnapshot,
    required SessionAnswers sessionAnswers,
    required String? section,
    required Set<String> excludedQuestionCodes,
  }) sync* {
    final selectedQuestionCodes = {...excludedQuestionCodes};

    for (final question in questions) {
      if ((section != null && question.section != section) ||
          selectedQuestionCodes.contains(question.code) ||
          !isEligible(
            question: question,
            mode: mode,
            progressSnapshot: progressSnapshot,
            sessionAnswers: sessionAnswers,
          )) {
        continue;
      }

      selectedQuestionCodes.add(question.code);
      yield question;
    }
  }

  PracticeQuestionSummary summarize({
    required Iterable<Question> questions,
    required QuestionProgressSnapshot progressSnapshot,
  }) {
    var totalCount = 0;
    var masteredCount = 0;
    var needsReviewCount = 0;
    var unansweredCount = 0;
    final unansweredCountsBySection = <String, int>{};
    final knownQuestionCodes = <String>{};

    for (final question in questions) {
      if (!knownQuestionCodes.add(question.code)) {
        continue;
      }

      totalCount += 1;
      switch (lifetimeStatusFor(question, progressSnapshot)) {
        case LifetimeQuestionStatus.mastered:
          masteredCount += 1;
        case LifetimeQuestionStatus.needsReview:
          needsReviewCount += 1;
        case LifetimeQuestionStatus.unanswered:
          unansweredCount += 1;
          unansweredCountsBySection.update(
            question.section,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
      }
    }

    return PracticeQuestionSummary(
      totalCount: totalCount,
      masteredCount: masteredCount,
      needsReviewCount: needsReviewCount,
      unansweredCount: unansweredCount,
      unansweredCountsBySection: unansweredCountsBySection,
    );
  }
}
