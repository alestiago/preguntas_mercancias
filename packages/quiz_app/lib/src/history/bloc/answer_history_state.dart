part of 'answer_history_bloc.dart';

@immutable
sealed class AnswerHistoryState extends Equatable {
  const AnswerHistoryState();

  @override
  List<Object?> get props => const [];
}

final class AnswerHistoryLoading extends AnswerHistoryState {
  const AnswerHistoryLoading();
}

final class AnswerHistoryFailure extends AnswerHistoryState {
  const AnswerHistoryFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

final class AnswerHistoryEmpty extends AnswerHistoryState {
  const AnswerHistoryEmpty();
}

final class AnswerHistoryLoaded extends AnswerHistoryState {
  AnswerHistoryLoaded({
    required Iterable<AnswerHistorySection> sections,
    required this.hasMore,
    this.isLoadingMore = false,
  }) : sections = List.unmodifiable(sections);

  final List<AnswerHistorySection> sections;
  final bool hasMore;
  final bool isLoadingMore;

  AnswerHistoryLoaded copyWith({bool? isLoadingMore}) {
    return AnswerHistoryLoaded(
      sections: sections,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [sections, hasMore, isLoadingMore];
}

final class AnswerHistorySection extends Equatable {
  AnswerHistorySection({
    required this.date,
    required Iterable<AnswerHistoryEntry> entries,
  }) : entries = List.unmodifiable(entries);

  final DateTime date;
  final List<AnswerHistoryEntry> entries;

  @override
  List<Object?> get props => [date, entries];
}

final class AnswerHistoryEntry extends Equatable {
  const AnswerHistoryEntry({required this.answer, required this.question});

  final QuestionAnswerRecord answer;
  final Question? question;

  @override
  List<Object?> get props => [answer, question];
}
