import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exam_repository/exam_repository.dart';

/// An [ExamRepository] in memory, with the same contract. Like the real
/// one, it knows nothing of answers: a simulacro's answer is the write it is
/// given in [recordExamAnswer], which the app sends to its study progress.
class FakeExamRepository implements ExamRepository {
  FakeExamRepository();

  /// A repository that is closed when the current test ends.
  factory FakeExamRepository.closedAfterTest() {
    final repository = FakeExamRepository();
    addTearDown(repository.close);
    return repository;
  }

  /// Tells the result watchers, which read again on each change.
  final WatchedValue<int> _revision = WatchedValue(0);

  /// Saved exam results with their questions, in the order they were saved.
  final List<(ExamResultRecord, List<ExamResultQuestionRecord>)>
  recordedExamResults = [];
  int closeCallCount = 0;

  /// The bank's simulacro in progress. Tests may set it, which also tells
  /// its watchers.
  ExamAttemptRecord? get examAttempt => _examAttempt.value;
  set examAttempt(ExamAttemptRecord? attempt) => _examAttempt.value = attempt;
  final WatchedValue<ExamAttemptRecord?> _examAttempt = WatchedValue(null);

  /// Every attempt saved, oldest first, with answers or on their own.
  final List<ExamAttemptRecord> savedExamAttempts = [];

  /// When set, saving an attempt on its own fails with it. Saving one with an
  /// answer still works, as the answer's transaction does.
  Object? examAttemptSaveError;

  @override
  Future<void> recordExamAnswer(
    ExamAttemptRecord examAttempt, {
    required Future<void> Function() recordAnswer,
  }) async {
    await recordAnswer();
    _replaceExamAttempt(examAttempt);
  }

  @override
  Future<void> recordExamResult(
    ExamResultRecord result, {
    required List<ExamResultQuestionRecord> questions,
  }) async {
    result.checkQuestions(questions);
    if (recordedExamResults.any((entry) => entry.$1.id == result.id)) {
      throw StateError('An exam result with id ${result.id} already exists.');
    }
    recordedExamResults.add((result, List.unmodifiable(questions)));
    if (examAttempt?.id == result.id) {
      examAttempt = null;
    }
    _revision.value += 1;
  }

  @override
  Future<void> saveExamAttempt(ExamAttemptRecord attempt) async {
    if (examAttemptSaveError case final error?) {
      throw error;
    }
    _replaceExamAttempt(attempt);
  }

  void _replaceExamAttempt(ExamAttemptRecord attempt) {
    examAttempt = attempt;
    savedExamAttempts.add(attempt);
  }

  @override
  Future<ExamAttemptRecord?> loadExamAttempt() async => examAttempt;

  @override
  Stream<ExamAttemptRecord?> watchExamAttempt() => _examAttempt.watch();

  @override
  Future<void> discardExamAttempt(int id) async {
    if (examAttempt?.id == id) {
      examAttempt = null;
    }
  }

  @override
  Stream<ListPage<ExamResultRecord>> watchExamResults({required int limit}) {
    _checkLimit(limit);
    return _watchRead(() {
      final results = [for (final entry in recordedExamResults) entry.$1]
        ..sort((a, b) {
          final finishOrder = b.finishedAt.compareTo(a.finishedAt);
          return finishOrder != 0 ? finishOrder : b.id.compareTo(a.id);
        });
      return ListPage(
        items: results.take(limit),
        hasMore: results.length > limit,
      );
    });
  }

  @override
  Future<Map<int, ExamResultRecord>> loadExamResultsByIds(
    Iterable<int> ids,
  ) async {
    final idSet = ids.toSet();
    return {
      for (final (result, _) in recordedExamResults)
        if (idSet.contains(result.id)) result.id: result,
    };
  }

  @override
  Future<List<ExamResultQuestionRecord>> loadExamResultQuestions(
    int examResultId,
  ) async {
    for (final (result, questions) in recordedExamResults) {
      if (result.id == examResultId) {
        return questions;
      }
    }
    return const [];
  }

  /// Clears the simulacros. Answers and progress are [studyProgress]'s, which
  /// the app clears on its own.
  @override
  Future<void> clear() async {
    if (examAttempt != null) {
      examAttempt = null;
    }
    recordedExamResults.clear();
    _revision.value += 1;
  }

  @override
  Future<void> close() async {
    closeCallCount += 1;
    unawaited(_examAttempt.close());
    await _revision.close();
  }

  /// Emits [read] on listen, then again after every change.
  Stream<T> _watchRead<T>(T Function() read) =>
      _revision.watch().map((_) => read());

  static void _checkLimit(int limit) {
    if (limit < 1) {
      throw RangeError.range(limit, 1, null, 'limit');
    }
  }
}
