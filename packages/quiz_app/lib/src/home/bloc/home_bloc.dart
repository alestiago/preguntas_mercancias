import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../app/load_question_catalog.dart';
import '../../practice/session/practice_question_policy.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Loads the catalog once per read, then follows the progress through it.
///
/// A read restarts on retry. The restartable handler's emitter is the guard
/// against stale results: once a newer read starts, the older one can no
/// longer emit, even when its catalog arrives late.
final class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this.loadQuestionCatalog,
    required this.questionProgressStore,
  }) : super(const AsyncLoading()) {
    on<HomeReadRequested>(_onReadRequested, transformer: restartable());
  }

  final LoadQuestionCatalog loadQuestionCatalog;
  final QuestionProgressStore questionProgressStore;

  Future<void> _onReadRequested(
    HomeReadRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const AsyncLoading());
    final QuestionCatalog catalog;
    try {
      catalog = await loadQuestionCatalog();
    } catch (error) {
      if (!emit.isDone) {
        emit(AsyncFailure(error));
      }
      return;
    }
    if (emit.isDone) {
      return;
    }

    // The watch emits the current progress first, then every change.
    await emit.forEach<QuestionProgressSnapshot>(
      questionProgressStore.watchSnapshot(),
      onData: (progressSnapshot) => AsyncData(
        HomeData(catalog: catalog, progressSnapshot: progressSnapshot),
      ),
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        return AsyncFailure(error);
      },
    );
  }
}
