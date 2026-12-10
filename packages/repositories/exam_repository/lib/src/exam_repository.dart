import 'package:dart_kit/dart_kit.dart';

import 'exam_attempt_record.dart';
import 'exam_result_record.dart';

/// The simulacros of one bank: the one in progress (ADR 0009) and the saved
/// results (ADR 0008).
///
/// Answers and progress are `StudyProgressRepository`'s (ADR 0011). A
/// simulacro's answer is written by it inside this repository's transaction
/// (see [recordExamAnswer]).
///
/// Future-returning operations surface storage failures to their caller.
/// Watch operations surface failures as stream errors. The component that
/// creates the repository owns it and must call [close] after all consumers
/// have stopped listening; injected feature state objects must not close it.
abstract interface class ExamRepository {
  /// Saves [examAttempt], a simulacro as it is with its latest answer, and
  /// runs [recordAnswer], which writes that answer, in one transaction: both
  /// or neither (ADR 0009).
  ///
  /// [recordAnswer] must write to the same database, such as
  /// `StudyProgressRepository.recordAnswer`, so that it joins the
  /// transaction. The repository doesn't know how answers are recorded.
  Future<void> recordExamAnswer(
    ExamAttemptRecord examAttempt, {
    required Future<void> Function() recordAnswer,
  });

  /// Saves [attempt] as this bank's simulacro in progress, replacing the one
  /// with its id and any other of the bank: a bank has one at most
  /// (ADR 0009).
  Future<void> saveExamAttempt(ExamAttemptRecord attempt);

  /// Loads this bank's simulacro in progress, if any.
  Future<ExamAttemptRecord?> loadExamAttempt();

  /// Emits this bank's simulacro in progress (or null) on subscription and on
  /// observed changes. Errors are emitted on the stream, and writes through
  /// another repository on the same database are observed.
  Stream<ExamAttemptRecord?> watchExamAttempt();

  /// Deletes the simulacro in progress [id]. Its answers stay. Does nothing if
  /// there is none.
  Future<void> discardExamAttempt(int id);

  /// Atomically saves a finished exam and its [questions], in the order they
  /// were asked, and deletes the simulacro in progress with its id.
  ///
  /// Throws an [ArgumentError] if [questions] don't add up to the counts of
  /// [result] (see [ExamResultRecord.checkQuestions]). Saving a second result
  /// with the same id fails.
  Future<void> recordExamResult(
    ExamResultRecord result, {
    required List<ExamResultQuestionRecord> questions,
  });

  /// Emits at most [limit] saved exam results, newest finished first, on
  /// subscription and on observed changes.
  ///
  /// Equal finish times are ordered by the larger id first. The page reports
  /// whether increasing [limit] can reveal older results. Errors and
  /// visibility follow [watchExamAttempt]. A [limit] below one throws a
  /// [RangeError].
  Stream<ListPage<ExamResultRecord>> watchExamResults({required int limit});

  /// Loads the saved exam results among [ids], by id. Ids without a saved
  /// result in this repository's bank, such as abandoned exams, are left out.
  Future<Map<int, ExamResultRecord>> loadExamResultsByIds(Iterable<int> ids);

  /// Loads the questions of the saved exam [examResultId], in the order they
  /// were asked. Empty if this repository's bank has no such result.
  Future<List<ExamResultQuestionRecord>> loadExamResultQuestions(
    int examResultId,
  );

  /// Removes the saved exam results and the simulacro in progress. Answers
  /// and progress are cleared by `StudyProgressRepository.clear`.
  Future<void> clear();

  /// Releases the resources the repository owns. The database belongs to
  /// whoever opened it, who closes it after every repository using it.
  Future<void> close();
}
