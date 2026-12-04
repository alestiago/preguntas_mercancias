import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

/// Where a search of the answer history is.
enum AnswerHistorySearchStatus {
  /// Nothing worth searching is typed: every answer shows.
  idle,

  /// A search runs. The questions of the one before still show.
  searching,
  done,
  failure,
}

@immutable
final class AnswerHistorySearchState extends Equatable {
  AnswerHistorySearchState({
    this.text = '',
    Set<String>? questionCodes,
    this.status = AnswerHistorySearchStatus.idle,
  }) : questionCodes = questionCodes == null
           ? null
           : Set.unmodifiable(questionCodes);

  /// The text as typed.
  final String text;

  /// The questions whose answers show, or null for every answer.
  final Set<String>? questionCodes;
  final AnswerHistorySearchStatus status;

  @override
  List<Object?> get props => [text, questionCodes, status];
}

/// Turns the text typed in the answer history into the questions whose
/// answers it shows.
///
/// It searches like the question search (words, law or code, ignoring case
/// and accents), so the history can then be filtered in the store and pages
/// stay whole.
final class AnswerHistorySearchCubit extends Cubit<AnswerHistorySearchState> {
  AnswerHistorySearchCubit({
    required this._questionSearch,
    required this._catalog,
    this.typingPause = const Duration(milliseconds: 250),
  }) : super(AnswerHistorySearchState());

  final QuestionSearch _questionSearch;
  final QuestionCatalog _catalog;

  /// How long typing must pause before a search runs.
  final Duration typingPause;

  final _searches = LoadGeneration();
  Timer? _pause;

  void textChanged(String text) {
    if (text == state.text) {
      return;
    }
    _pause?.cancel();
    // One character matches nearly every question, so, like the question
    // search, it counts as nothing typed.
    if (text.trim().length < 2) {
      _searches.invalidate();
      emit(AnswerHistorySearchState(text: text));
      return;
    }
    emit(
      AnswerHistorySearchState(
        text: text,
        questionCodes: state.questionCodes,
        status: AnswerHistorySearchStatus.searching,
      ),
    );
    _pause = Timer(typingPause, _search);
  }

  /// Searches again after a failure.
  void retry() {
    if (state.status != AnswerHistorySearchStatus.failure) {
      return;
    }
    emit(
      AnswerHistorySearchState(
        text: state.text,
        questionCodes: state.questionCodes,
        status: AnswerHistorySearchStatus.searching,
      ),
    );
    unawaited(_search());
  }

  Future<void> _search() async {
    final generation = _searches.start();
    final text = state.text;
    try {
      // Cheap when home already indexed the catalog.
      await _questionSearch.ensureIndexed(_catalog);
      final codes = await _questionSearch.findAllCodes(
        QuestionSearchQuery(text: text),
      );
      if (isClosed || !_searches.isCurrent(generation)) {
        return;
      }
      emit(
        AnswerHistorySearchState(
          text: text,
          questionCodes: codes.toSet(),
          status: AnswerHistorySearchStatus.done,
        ),
      );
    } catch (error, stackTrace) {
      if (isClosed || !_searches.isCurrent(generation)) {
        return;
      }
      addError(error, stackTrace);
      emit(
        AnswerHistorySearchState(
          text: text,
          questionCodes: state.questionCodes,
          status: AnswerHistorySearchStatus.failure,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _pause?.cancel();
    _searches.invalidate();
    return super.close();
  }
}
