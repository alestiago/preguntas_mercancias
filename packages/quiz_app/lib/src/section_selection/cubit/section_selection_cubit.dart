import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../practice/session/practice_question_policy.dart';

/// What the section choice shows: loading, the progress, or a failure.
typedef SectionSelectionState = AsyncState<SectionSelectionData>;

/// The progress through every section together and through each one.
@immutable
final class SectionSelectionData extends Equatable {
  SectionSelectionData({
    required List<QuestionSection> sections,
    required QuestionCatalog catalog,
    required this.progressSnapshot,
  }) : all = practiceQuestionPolicy.summarize(
         questions: catalog.questions,
         progressSnapshot: progressSnapshot,
       ),
       sections = List.unmodifiable([
         for (final section in sections)
           SectionProgress(
             section: section,
             summary: practiceQuestionPolicy.summarize(
               questions: catalog.questions.where(
                 (question) => question.section == section.code,
               ),
               progressSnapshot: progressSnapshot,
             ),
           ),
       ]);

  final QuestionProgressSnapshot progressSnapshot;

  /// The progress through every section together.
  final PracticeQuestionSummary all;

  /// The progress through each section, in the bank's order.
  final List<SectionProgress> sections;

  @override
  List<Object?> get props => [progressSnapshot, all, sections];
}

/// One section and the progress through its questions.
@immutable
final class SectionProgress extends Equatable {
  const SectionProgress({required this.section, required this.summary});

  final QuestionSection section;
  final PracticeQuestionSummary summary;

  @override
  List<Object?> get props => [section, summary];
}

/// Follows the progress through each section of [catalog], so the counts are
/// current when the user comes back from practicing one.
final class SectionSelectionCubit extends Cubit<SectionSelectionState> {
  SectionSelectionCubit({
    required this.catalog,
    required this.sections,
    required this.studyProgressRepository,
  }) : super(const AsyncLoading());

  final QuestionCatalog catalog;
  final List<QuestionSection> sections;
  final StudyProgressRepository studyProgressRepository;

  StreamSubscription<QuestionProgressSnapshot>? _subscription;

  /// Starts following the progress, or follows it again after a failure.
  void watch() {
    unawaited(_subscription?.cancel());
    emit(const AsyncLoading());
    // The watch emits the current progress first, then every change.
    _subscription = studyProgressRepository.watchSnapshot().listen(
      (progressSnapshot) => emit(
        AsyncData(
          SectionSelectionData(
            sections: sections,
            catalog: catalog,
            progressSnapshot: progressSnapshot,
          ),
        ),
      ),
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(AsyncFailure(error));
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
