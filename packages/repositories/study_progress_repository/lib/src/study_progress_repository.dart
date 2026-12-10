import 'package:dart_kit/dart_kit.dart';

import 'question_answer_record.dart';
import 'question_progress_snapshot.dart';

/// Every answer of one bank and the lifetime progress they add up to (ADR
/// 0002, ADR 0011).
///
/// Future-returning operations surface storage failures to their caller.
/// Watch operations surface failures as stream errors. The component that
/// creates the repository owns it and must call [close] after all consumers
/// have stopped listening; injected feature state objects must not close it.
abstract interface class StudyProgressRepository {
  /// Loads the current immutable aggregate progress snapshot.
  Future<QuestionProgressSnapshot> loadSnapshot();

  /// Emits the current snapshot on subscription, then every observed change.
  ///
  /// Errors from the underlying storage are emitted on the stream. Changes
  /// made through another repository on the same database are observed too.
  Stream<QuestionProgressSnapshot> watchSnapshot();

  /// Emits at most [limit] immutable answer attempts, newest first, on
  /// subscription and on observed changes.
  ///
  /// Equal timestamps are ordered by newest insertion first. The page reports
  /// whether increasing [limit] can reveal older attempts. Callers must not
  /// use the relative order of equal timestamps as record identity. Errors
  /// and visibility follow [watchSnapshot]. A [limit] below one throws a
  /// [RangeError].
  ///
  /// With [questionCodes], only the attempts at those questions, such as the
  /// ones a search matched. An empty set matches nothing.
  Stream<ListPage<QuestionAnswerRecord>> watchAnswerHistory({
    required int limit,
    Set<String>? questionCodes,
  });

  /// Atomically appends [answer] and updates its aggregate question progress.
  ///
  /// Called inside another write's transaction on the same database, such as
  /// saving the simulacro in progress (ADR 0009), it joins that transaction.
  Future<void> recordAnswer(QuestionAnswerRecord answer);

  /// Deletes every answer and the progress of this bank. Simulacros are kept
  /// apart (ADR 0011): resetting progress clears them in their own
  /// repository.
  Future<void> clear();

  /// Releases the resources the repository owns. The database belongs to
  /// whoever opened it, who closes it after every repository using it.
  Future<void> close();
}
