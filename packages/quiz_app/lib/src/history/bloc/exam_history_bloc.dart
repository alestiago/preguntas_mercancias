import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

part 'exam_history_event.dart';
part 'exam_history_state.dart';

/// Watches the saved simulacros, newest first, one page at a time.
final class ExamHistoryBloc extends Bloc<ExamHistoryEvent, ExamHistoryState> {
  ExamHistoryBloc({required this.questionProgressStore, int pageSize = 50})
    : _pageSize = pageSize,
      _visibleLimit = pageSize,
      assert(pageSize > 0),
      super(const ExamHistoryLoading()) {
    on<ExamHistoryRetried>(_onRetried);
    on<ExamHistoryMoreRequested>(_onMoreRequested);
    on<_ExamHistoryObservationRequested>(
      _onObservationRequested,
      transformer: restartable(),
    );

    add(_ExamHistoryObservationRequested(_visibleLimit));
  }

  final QuestionProgressStore questionProgressStore;
  final int _pageSize;
  int _visibleLimit;

  void _onRetried(ExamHistoryRetried event, Emitter<ExamHistoryState> emit) {
    emit(const ExamHistoryLoading());
    add(_ExamHistoryObservationRequested(_visibleLimit));
  }

  void _onMoreRequested(
    ExamHistoryMoreRequested event,
    Emitter<ExamHistoryState> emit,
  ) {
    final currentState = state;
    // Requests while a page loads, or with nothing left, are ignored on
    // purpose.
    if (currentState is! ExamHistoryLoaded ||
        !currentState.hasMore ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    _visibleLimit += _pageSize;
    add(_ExamHistoryObservationRequested(_visibleLimit));
  }

  Future<void> _onObservationRequested(
    _ExamHistoryObservationRequested event,
    Emitter<ExamHistoryState> emit,
  ) {
    return emit.forEach<ExamResultHistoryPage>(
      questionProgressStore.watchExamResults(limit: event.limit),
      onData: (page) => page.results.isEmpty
          ? const ExamHistoryEmpty()
          : ExamHistoryLoaded(results: page.results, hasMore: page.hasMore),
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        return ExamHistoryFailure(error);
      },
    );
  }
}
