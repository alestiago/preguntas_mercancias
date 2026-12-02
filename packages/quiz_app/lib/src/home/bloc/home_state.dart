part of 'home_bloc.dart';

/// What home shows: loading, the catalog with its progress, or a failure.
typedef HomeState = AsyncState<HomeData>;

/// The catalog and the person's progress through it, once both are known.
@immutable
final class HomeData extends Equatable {
  HomeData({required this.catalog, required this.progressSnapshot})
    : questionSummary = practiceQuestionPolicy.summarize(
        questions: catalog.questions,
        progressSnapshot: progressSnapshot,
      );

  final QuestionCatalog catalog;
  final QuestionProgressSnapshot progressSnapshot;
  final PracticeQuestionSummary questionSummary;

  List<Question> get questions => catalog.questions;

  int get totalQuestionCount => questionSummary.totalCount;

  int get correctQuestionCount => questionSummary.masteredCount;

  int get incorrectQuestionCount => questionSummary.needsReviewCount;

  int get unansweredQuestionCount => questionSummary.unansweredCount;

  Map<String, int> get pendingQuestionCountsBySection =>
      questionSummary.unansweredCountsBySection;

  @override
  List<Object?> get props => [catalog, progressSnapshot];
}
