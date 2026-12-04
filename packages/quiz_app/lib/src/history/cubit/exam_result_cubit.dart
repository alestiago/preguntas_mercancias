import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../practice/summary/practice_summary_exam_result.dart';
import '../../practice/summary/practice_summary.dart';

/// Loads the questions of one saved simulacro and rebuilds its summary.
final class ExamResultCubit extends Cubit<AsyncState<PracticeSummary>> {
  ExamResultCubit({
    required this.questionProgressStore,
    required this.catalog,
    required this.result,
  }) : super(const AsyncState.loading());

  final QuestionProgressStore questionProgressStore;
  final QuestionCatalog catalog;
  final ExamResultRecord result;

  /// Loads the summary, again after a failure.
  Future<void> load() async {
    if (state is! AsyncLoading<PracticeSummary>) {
      emit(const AsyncState.loading());
    }
    try {
      final questions = await questionProgressStore.loadExamResultQuestions(
        result.id,
      );
      emit(
        AsyncState.data(
          practiceSummaryFromExamResult(
            result,
            questions,
            questionsByCode: catalog.byCode,
          ),
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(AsyncState.failure(error));
    }
  }
}
