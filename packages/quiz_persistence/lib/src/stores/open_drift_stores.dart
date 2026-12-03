import 'package:quiz_questions/quiz_questions.dart';

import '../database/quiz_database.dart';
import 'drift_exam_preset_store.dart';
import 'drift_question_progress_store.dart';

/// Opens the stores of [bankId] on one database file called [databaseName].
///
/// They share one connection, so their watchers see each other's writes. Each
/// must be closed; the database closes with the last one.
({
  DriftQuestionProgressStore questionProgressStore,
  DriftExamPresetStore examPresetStore,
})
openDriftStores({
  required String databaseName,
  required String bankId,
  required Iterable<ExamPreset> defaultExamPresets,
}) {
  final database = QuizDatabase.named(databaseName);
  var openStoreCount = 2;
  Future<void>? closing;
  Future<void> closeDatabase() async {
    openStoreCount -= 1;
    if (openStoreCount == 0) {
      await (closing ??= database.close());
    }
  }

  return (
    questionProgressStore: DriftQuestionProgressStore(
      database,
      bankId: bankId,
      closeDatabase: closeDatabase,
    ),
    examPresetStore: DriftExamPresetStore(
      database,
      bankId: bankId,
      defaultPresets: defaultExamPresets,
      closeDatabase: closeDatabase,
    ),
  );
}
