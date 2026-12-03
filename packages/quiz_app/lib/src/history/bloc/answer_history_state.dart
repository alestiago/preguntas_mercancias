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
    this.onlyIncorrect = false,
  }) : sections = List.unmodifiable(sections);

  /// The loaded answers by day, newest first. With [onlyIncorrect], only the
  /// incorrect ones, so it can be empty while answers exist.
  final List<AnswerHistorySection> sections;
  final bool hasMore;
  final bool isLoadingMore;
  final bool onlyIncorrect;

  AnswerHistoryLoaded copyWith({bool? isLoadingMore}) {
    return AnswerHistoryLoaded(
      sections: sections,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      onlyIncorrect: onlyIncorrect,
    );
  }

  @override
  List<Object?> get props => [sections, hasMore, isLoadingMore, onlyIncorrect];
}

final class AnswerHistorySection extends Equatable {
  AnswerHistorySection({
    required this.date,
    required Iterable<AnswerHistoryEntry> entries,
    Map<int, ExamResultRecord> examResults = const {},
  }) : entries = List.unmodifiable(entries),
       examResults = Map.unmodifiable(examResults);

  final DateTime date;

  /// Every answer of the day, newest first.
  final List<AnswerHistoryEntry> entries;

  /// The finished simulacros some of [entries] were given in, by id.
  final Map<int, ExamResultRecord> examResults;

  /// [entries] as shown: the answers of one finished simulacro fold into one
  /// group, where its newest answer is. Answers of an abandoned simulacro
  /// have no result and stay on their own.
  List<AnswerHistoryItem> get items {
    // Each simulacro's answers, then one row per answer or simulacro, where
    // its newest answer is.
    final groups = <int, List<AnswerHistoryEntry>>{};
    for (final entry in entries) {
      if (examResults.containsKey(entry.answer.examSessionId)) {
        groups.putIfAbsent(entry.answer.examSessionId!, () => []).add(entry);
      }
    }
    final shownGroups = <int>{};
    return List.unmodifiable([
      for (final entry in entries)
        if (examResults[entry.answer.examSessionId] case final result?)
          if (shownGroups.add(result.id))
            AnswerHistoryExamGroup(result: result, entries: groups[result.id]!)
          else
            ...[]
        else
          entry,
    ]);
  }

  @override
  List<Object?> get props => [date, entries, examResults];
}

/// One row of the answer history: an answer, or a simulacro's answers.
sealed class AnswerHistoryItem extends Equatable {
  const AnswerHistoryItem();
}

final class AnswerHistoryEntry extends AnswerHistoryItem {
  const AnswerHistoryEntry({required this.answer, required this.question});

  final QuestionAnswerRecord answer;
  final Question? question;

  @override
  List<Object?> get props => [answer, question];
}

/// The answers given in one finished simulacro, newest first.
final class AnswerHistoryExamGroup extends AnswerHistoryItem {
  AnswerHistoryExamGroup({
    required this.result,
    required Iterable<AnswerHistoryEntry> entries,
  }) : entries = List.unmodifiable(entries);

  final ExamResultRecord result;
  final List<AnswerHistoryEntry> entries;

  @override
  List<Object?> get props => [result, entries];
}
