import 'package:quiz_persistence/quiz_persistence.dart';

import '../../shared/state/action_cubit.dart';

/// Clears the bank's progress. A repeated confirmation while one clear runs
/// is ignored on purpose: it must not issue another destructive write.
final class ProgressResetCubit extends ActionCubit {
  ProgressResetCubit({required this.questionProgressStore});

  final QuestionProgressStore questionProgressStore;

  Future<bool> reset() => run(questionProgressStore.clear);
}
