import '../models/models.dart';

/// Durable question-attempt and aggregate-progress storage.
///
/// Future-returning operations surface storage failures to their caller.
/// Watch operations surface failures as stream errors. The component that
/// creates a store owns it and must call [close] after all consumers have
/// stopped listening; injected feature state objects must not close the store.
abstract interface class QuestionProgressStore {
  /// Loads the current immutable aggregate progress snapshot.
  Future<QuestionProgressSnapshot> loadSnapshot();

  /// Emits the current snapshot on subscription, then every observed change.
  ///
  /// Errors from the underlying storage are emitted on the stream. Changes
  /// made through another store are observable when both stores share the
  /// same underlying database.
  Stream<QuestionProgressSnapshot> watchSnapshot();

  /// Loads at most [limit] immutable answer attempts, newest first.
  ///
  /// Equal timestamps are ordered by newest insertion first. The returned
  /// page reports whether increasing [limit] can reveal older attempts. Callers
  /// must not use the relative order of equal timestamps as record identity.
  Future<QuestionAnswerHistoryPage> loadAnswerHistory({required int limit});

  /// Emits a bounded history prefix on subscription and observed changes.
  ///
  /// Ordering, errors, and cross-store visibility follow
  /// [loadAnswerHistory] and [watchSnapshot].
  Stream<QuestionAnswerHistoryPage> watchAnswerHistory({required int limit});

  /// Atomically appends [answer] and updates its aggregate question progress.
  ///
  /// With [examAttempt], the simulacro that [answer] belongs to, as it is
  /// with [answer], is saved in the same transaction, like
  /// [saveExamAttempt].
  Future<void> recordAnswer(
    QuestionAnswerRecord answer, {
    ExamAttemptRecord? examAttempt,
  });

  /// Saves [attempt] as this bank's simulacro in progress, replacing the one
  /// with its id and any other of the bank: a bank has one at most
  /// (ADR 0009).
  Future<void> saveExamAttempt(ExamAttemptRecord attempt);

  /// Loads this bank's simulacro in progress, if any.
  Future<ExamAttemptRecord?> loadExamAttempt();

  /// Emits this bank's simulacro in progress (or null) on subscription and on
  /// observed changes. Errors and cross-store visibility follow
  /// [watchSnapshot].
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

  /// Loads at most [limit] saved exam results, newest finished first.
  ///
  /// Equal finish times are ordered by the larger id first. The returned page
  /// reports whether increasing [limit] can reveal older results.
  Future<ExamResultHistoryPage> loadExamResults({required int limit});

  /// Emits a bounded prefix of saved exam results on subscription and on
  /// observed changes. Ordering, errors, and cross-store visibility follow
  /// [loadExamResults] and [watchSnapshot].
  Stream<ExamResultHistoryPage> watchExamResults({required int limit});

  /// Loads the saved exam results among [ids], by id. Ids without a saved
  /// result in this store's bank, such as abandoned exams, are left out.
  Future<Map<int, ExamResultRecord>> loadExamResultsByIds(Iterable<int> ids);

  /// Loads the questions of the saved exam [examResultId], in the order they
  /// were asked. Empty if this store's bank has no such result.
  Future<List<ExamResultQuestionRecord>> loadExamResultQuestions(
    int examResultId,
  );

  /// Removes all answer attempts, aggregate question progress, saved exam
  /// results and the simulacro in progress.
  Future<void> clear();

  /// Releases resources owned by this store.
  ///
  /// Consumers must cancel subscriptions and stop using the store first.
  Future<void> close();
}
