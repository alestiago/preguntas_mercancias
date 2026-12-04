import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

class FakeQuestionProgressStore implements QuestionProgressStore {
  FakeQuestionProgressStore();

  /// A store that is closed when the current test ends.
  factory FakeQuestionProgressStore.closedAfterTest() {
    final store = FakeQuestionProgressStore();
    addTearDown(store.close);
    return store;
  }

  final Map<String, QuestionProgress> _progressByQuestionCode = {};
  final StreamController<QuestionProgressSnapshot> _controller =
      StreamController<QuestionProgressSnapshot>.broadcast();

  final List<QuestionAnswerRecord> recordedAnswers = [];

  /// Saved exam results with their questions, in the order they were saved.
  final List<(ExamResultRecord, List<ExamResultQuestionRecord>)>
  recordedExamResults = [];
  int closeCallCount = 0;

  /// The bank's simulacro in progress. Tests may set it before the app reads
  /// it.
  ExamAttemptRecord? examAttempt;

  /// Every attempt saved, oldest first, with answers or on their own.
  final List<ExamAttemptRecord> savedExamAttempts = [];

  /// When set, saving an attempt on its own fails with it. Saving one with an
  /// answer still works, as the answer's transaction does.
  Object? examAttemptSaveError;

  final StreamController<ExamAttemptRecord?> _attemptController =
      StreamController<ExamAttemptRecord?>.broadcast();

  @override
  Future<QuestionProgressSnapshot> loadSnapshot() async {
    return _snapshot;
  }

  @override
  Stream<QuestionProgressSnapshot> watchSnapshot() =>
      _watch(() => _snapshot, _controller.stream);

  @override
  Stream<ListPage<QuestionAnswerRecord>> watchAnswerHistory({
    required int limit,
  }) {
    _checkLimit(limit);
    return _watchRead(() {
      final indexedAnswers = recordedAnswers.indexed.toList(growable: false)
        ..sort((a, b) {
          final timestampOrder = b.$2.answeredAt.compareTo(a.$2.answeredAt);
          return timestampOrder != 0 ? timestampOrder : b.$1.compareTo(a.$1);
        });
      return ListPage(
        items: indexedAnswers.take(limit).map((entry) => entry.$2),
        hasMore: indexedAnswers.length > limit,
      );
    });
  }

  @override
  Future<void> recordAnswer(
    QuestionAnswerRecord answer, {
    ExamAttemptRecord? examAttempt,
  }) async {
    recordedAnswers.add(answer);
    if (examAttempt != null) {
      _replaceExamAttempt(examAttempt);
    }

    _progressByQuestionCode[answer.questionCode] = QuestionProgress.afterAnswer(
      answer,
      previous: _progressByQuestionCode[answer.questionCode],
    );

    _controller.add(_snapshot);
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
      _attemptController.add(null);
    }
    _controller.add(_snapshot);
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
    _attemptController.add(attempt);
  }

  @override
  Future<ExamAttemptRecord?> loadExamAttempt() async => examAttempt;

  @override
  Stream<ExamAttemptRecord?> watchExamAttempt() =>
      _watch(() => examAttempt, _attemptController.stream);

  @override
  Future<void> discardExamAttempt(int id) async {
    if (examAttempt?.id == id) {
      examAttempt = null;
      _attemptController.add(null);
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

  @override
  Future<void> clear() async {
    if (examAttempt != null) {
      examAttempt = null;
      _attemptController.add(null);
    }
    recordedExamResults.clear();
    recordedAnswers.clear();
    _progressByQuestionCode.clear();
    _controller.add(_snapshot);
  }

  void emitSnapshotError(Object error, [StackTrace? stackTrace]) {
    _controller.addError(error, stackTrace);
  }

  @override
  Future<void> close() {
    closeCallCount += 1;
    unawaited(_attemptController.close());
    return _controller.close();
  }

  /// Emits [current] on listen, then [changes]. It listens to [changes] at
  /// once, as the store's own streams do, so no change is missed.
  static Stream<T> _watch<T>(T Function() current, Stream<T> changes) {
    return Stream.multi((listener) {
      listener.add(current());
      final subscription = changes.listen(
        listener.add,
        onError: listener.addError,
        onDone: listener.close,
      );
      listener.onCancel = subscription.cancel;
    });
  }

  /// Emits [read] on listen, then again after every change, with the errors
  /// of [emitSnapshotError].
  Stream<T> _watchRead<T>(T Function() read) =>
      _watch(read, _controller.stream.map((_) => read()));

  static void _checkLimit(int limit) {
    if (limit < 1) {
      throw RangeError.range(limit, 1, null, 'limit');
    }
  }

  QuestionProgressSnapshot get _snapshot {
    return QuestionProgressSnapshot(byQuestionCode: _progressByQuestionCode);
  }
}
