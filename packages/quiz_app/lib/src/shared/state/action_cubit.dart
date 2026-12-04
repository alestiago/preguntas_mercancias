import 'package:bloc/bloc.dart';

/// Where a one-shot action, such as a save or a reset, is.
enum ActionStatus { idle, inProgress, success, failure }

/// Runs one-shot actions, one at a time, and tells how the last one went.
///
/// A subclass names its actions and runs each through [run].
class ActionCubit extends Cubit<ActionStatus> {
  ActionCubit() : super(ActionStatus.idle);

  bool get isBusy => state == ActionStatus.inProgress;

  /// Runs [action] and completes with whether it worked. A request while
  /// another runs is ignored on purpose and completes with false: a repeated
  /// tap must not write twice.
  Future<bool> run(Future<void> Function() action) async {
    if (isBusy) {
      return false;
    }
    emit(ActionStatus.inProgress);
    try {
      await action();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      if (!isClosed) {
        emit(ActionStatus.failure);
      }
      return false;
    }
    if (!isClosed) {
      emit(ActionStatus.success);
    }
    return true;
  }
}
