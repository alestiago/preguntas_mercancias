part of 'exam_history_bloc.dart';

@immutable
sealed class ExamHistoryState extends Equatable {
  const ExamHistoryState();

  @override
  List<Object?> get props => const [];
}

final class ExamHistoryLoading extends ExamHistoryState {
  const ExamHistoryLoading();
}

final class ExamHistoryFailure extends ExamHistoryState {
  const ExamHistoryFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

final class ExamHistoryEmpty extends ExamHistoryState {
  const ExamHistoryEmpty();
}

final class ExamHistoryLoaded extends ExamHistoryState {
  ExamHistoryLoaded({
    required Iterable<ExamResultRecord> results,
    required this.hasMore,
    this.isLoadingMore = false,
  }) : results = List.unmodifiable(results);

  /// Newest finished first.
  final List<ExamResultRecord> results;
  final bool hasMore;
  final bool isLoadingMore;

  ExamHistoryLoaded copyWith({bool? isLoadingMore}) {
    return ExamHistoryLoaded(
      results: results,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [results, hasMore, isLoadingMore];
}
