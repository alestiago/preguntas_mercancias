import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:search_repository/search_repository.dart';

import '../../practice/session/practice_question_policy.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Loads the catalog once per read, then follows the progress through it.
///
/// Once the bank loads, it starts indexing its questions and glossary for
/// search in the background (ADR 0011: work across repositories belongs to a
/// BLoC). An indexing failure is ignored here: the search and glossary pages
/// index again when they search, and show the failure with a retry.
///
/// A read restarts on retry. The restartable handler's emitter is the guard
/// against stale results: once a newer read starts, the older one can no
/// longer emit, even when its catalog arrives late.
final class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this.questionBank,
    required this.studyProgressRepository,
    required this.searchRepository,
  }) : super(const AsyncLoading()) {
    on<HomeReadRequested>(_onReadRequested, transformer: restartable());
  }

  final QuestionBankRepository questionBank;
  final StudyProgressRepository studyProgressRepository;
  final SearchRepository searchRepository;

  Future<void> _onReadRequested(
    HomeReadRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const AsyncLoading());
    final QuestionCatalog catalog;
    try {
      catalog = await questionBank.loadCatalog();
    } catch (error) {
      if (!emit.isDone) {
        emit(AsyncFailure(error));
      }
      return;
    }
    if (emit.isDone) {
      return;
    }
    _startIndexing(catalog);

    // The watch emits the current progress first, then every change.
    await emit.forEach<QuestionProgressSnapshot>(
      studyProgressRepository.watchSnapshot(),
      onData: (progressSnapshot) => AsyncData(
        HomeData(catalog: catalog, progressSnapshot: progressSnapshot),
      ),
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        return AsyncFailure(error);
      },
    );
  }

  /// Indexes the bank for search without waiting. Indexing the same catalog
  /// or glossary again is shared or skipped by the searches, so a retried read
  /// costs nothing.
  void _startIndexing(QuestionCatalog catalog) {
    unawaited(
      searchRepository
          .indexQuestions(catalog)
          .then<void>((_) {}, onError: (Object _) {}),
    );
    final glossary = questionBank.glossary;
    // An empty glossary is a bank without one, or one that failed to load.
    if (glossary.terms.isNotEmpty) {
      unawaited(
        searchRepository
            .indexGlossary(glossary)
            .then<void>((_) {}, onError: (Object _) {}),
      );
    }
  }
}
