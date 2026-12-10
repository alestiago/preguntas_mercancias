import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import '../shared/state/paged_list_cubit.dart';

/// Watches the saved simulacros, newest first, a page at a time.
typedef ExamHistoryCubit = PagedListCubit<ExamResultRecord>;

/// Watches every answer, newest first, a page at a time.
typedef AnswerHistoryCubit = PagedListCubit<AnswerHistoryEntry>;

/// The first [limit] answers, newest first, each with its question and the
/// finished simulacro it was given in. With [questionCodes], only the answers
/// to those questions.
///
/// Combines the answers of [studyProgress] with the simulacros of
/// [exams], which is a BLoC's job (ADR 0011).
Stream<ListPage<AnswerHistoryEntry>> watchAnswerHistory(
  StudyProgressRepository studyProgress,
  ExamRepository exams,
  QuestionCatalog catalog, {
  required int limit,
  Set<String>? questionCodes,
}) {
  return studyProgress
      .watchAnswerHistory(limit: limit, questionCodes: questionCodes)
      .asyncMap((page) async {
        final examResults = await exams.loadExamResultsByIds({
          for (final answer in page.items) ?answer.examSessionId,
        });
        return ListPage(
          items: [
            for (final answer in page.items)
              AnswerHistoryEntry(
                answer: answer,
                question: catalog.byCode[answer.questionCode],
                examResult: examResults[answer.examSessionId],
              ),
          ],
          hasMore: page.hasMore,
        );
      });
}

/// [entries], newest first, grouped by the device's local day.
List<AnswerHistorySection> groupAnswerHistoryByDay(
  Iterable<AnswerHistoryEntry> entries,
) {
  final entriesByDate = <DateTime, List<AnswerHistoryEntry>>{};
  // The store already orders them newest first, so no sort is needed.
  for (final entry in entries) {
    final answeredAt = entry.answer.answeredAt.toLocal();
    final date = DateTime(answeredAt.year, answeredAt.month, answeredAt.day);
    entriesByDate.putIfAbsent(date, () => []).add(entry);
  }
  return [
    for (final MapEntry(key: date, value: entries) in entriesByDate.entries)
      AnswerHistorySection(date: date, entries: entries),
  ];
}

/// The answers of one day.
final class AnswerHistorySection extends Equatable {
  AnswerHistorySection({
    required this.date,
    required Iterable<AnswerHistoryEntry> entries,
  }) : entries = List.unmodifiable(entries);

  final DateTime date;

  /// Every answer of the day, newest first.
  final List<AnswerHistoryEntry> entries;

  /// [entries] as shown: the answers of one finished simulacro fold into one
  /// group, where its newest answer is. Answers of an abandoned simulacro
  /// have no result and stay on their own.
  List<AnswerHistoryItem> get items {
    final groups = <int, List<AnswerHistoryEntry>>{};
    for (final entry in entries) {
      if (entry.examResult case final result?) {
        groups.putIfAbsent(result.id, () => []).add(entry);
      }
    }
    final shownGroups = <int>{};
    return List.unmodifiable([
      for (final entry in entries)
        if (entry.examResult case final result?)
          if (shownGroups.add(result.id))
            AnswerHistoryExamGroup(result: result, entries: groups[result.id]!)
          else
            ...[]
        else
          entry,
    ]);
  }

  @override
  List<Object?> get props => [date, entries];
}

/// One row of the answer history: an answer, or a simulacro's answers.
sealed class AnswerHistoryItem extends Equatable {
  const AnswerHistoryItem();
}

final class AnswerHistoryEntry extends AnswerHistoryItem {
  const AnswerHistoryEntry({
    required this.answer,
    required this.question,
    this.examResult,
  });

  final QuestionAnswerRecord answer;

  /// Null when the bank no longer has the question.
  final Question? question;

  /// The finished simulacro the answer was given in, if any.
  final ExamResultRecord? examResult;

  @override
  List<Object?> get props => [answer, question, examResult];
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
