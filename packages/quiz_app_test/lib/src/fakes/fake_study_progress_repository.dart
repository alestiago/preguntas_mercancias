import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

/// A [StudyProgressRepository] in memory, with the same contract: current
/// value first, history newest first and bounded.
class FakeStudyProgressRepository implements StudyProgressRepository {
  FakeStudyProgressRepository();

  /// A repository that is closed when the current test ends.
  factory FakeStudyProgressRepository.closedAfterTest() {
    final repository = FakeStudyProgressRepository();
    addTearDown(repository.close);
    return repository;
  }

  final Map<String, QuestionProgress> _progressByQuestionCode = {};

  /// The snapshot after each change. The history watch reads again on each.
  final WatchedValue<QuestionProgressSnapshot> _progress = WatchedValue(
    const QuestionProgressSnapshot.empty(),
  );

  /// Every answer recorded, oldest first.
  final List<QuestionAnswerRecord> recordedAnswers = [];
  int closeCallCount = 0;

  @override
  Future<QuestionProgressSnapshot> loadSnapshot() async => _snapshot;

  @override
  Stream<QuestionProgressSnapshot> watchSnapshot() => _progress.watch();

  @override
  Stream<ListPage<QuestionAnswerRecord>> watchAnswerHistory({
    required int limit,
    Set<String>? questionCodes,
  }) {
    if (limit < 1) {
      throw RangeError.range(limit, 1, null, 'limit');
    }
    return _progress.watch().map((_) {
      final indexedAnswers =
          recordedAnswers.indexed
              .where(
                (entry) =>
                    questionCodes == null ||
                    questionCodes.contains(entry.$2.questionCode),
              )
              .toList(growable: false)
            ..sort((a, b) {
              final timestampOrder = b.$2.answeredAt.compareTo(a.$2.answeredAt);
              return timestampOrder != 0
                  ? timestampOrder
                  : b.$1.compareTo(a.$1);
            });
      return ListPage(
        items: indexedAnswers.take(limit).map((entry) => entry.$2),
        hasMore: indexedAnswers.length > limit,
      );
    });
  }

  @override
  Future<void> recordAnswer(QuestionAnswerRecord answer) async {
    recordedAnswers.add(answer);
    _progressByQuestionCode[answer.questionCode] = QuestionProgress.afterAnswer(
      answer,
      previous: _progressByQuestionCode[answer.questionCode],
    );
    _progress.value = _snapshot;
  }

  @override
  Future<void> clear() async {
    recordedAnswers.clear();
    _progressByQuestionCode.clear();
    _progress.value = _snapshot;
  }

  /// Gives [error] to every snapshot and history watcher.
  void emitSnapshotError(Object error, [StackTrace? stackTrace]) {
    _progress.addError(error, stackTrace);
  }

  @override
  Future<void> close() {
    closeCallCount += 1;
    return _progress.close();
  }

  QuestionProgressSnapshot get _snapshot =>
      QuestionProgressSnapshot(byQuestionCode: _progressByQuestionCode);
}
