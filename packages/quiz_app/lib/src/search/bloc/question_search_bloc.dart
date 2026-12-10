import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:search_repository/search_repository.dart';

part 'question_search_event.dart';
part 'question_search_state.dart';

/// Searches the questions of [QuestionCatalog] as the user types.
///
/// It first makes sure the index is ready (cheap when home already did it).
/// Each change of text or section starts a new search and drops the results
/// of the one before.
final class QuestionSearchBloc
    extends Bloc<QuestionSearchEvent, QuestionSearchState> {
  QuestionSearchBloc({
    required this._searchRepository,
    required this._catalog,
    this.typingPause = const Duration(milliseconds: 250),
    this._pageSize = 30,
  }) : assert(_pageSize > 0),
       super(const QuestionSearchPreparing()) {
    on<_QuestionSearchPreparationRequested>(
      _onPreparationRequested,
      transformer: droppable(),
    );
    on<QuestionSearchTextChanged>(_onTextChanged);
    on<QuestionSearchSectionChanged>(_onSectionChanged);
    on<QuestionSearchMoreRequested>(_onMoreRequested);
    on<QuestionSearchRetried>(_onRetried);
    on<_QuestionSearchRequested>(
      _onSearchRequested,
      transformer: restartable(),
    );

    add(const _QuestionSearchPreparationRequested());
  }

  final SearchRepository _searchRepository;
  final QuestionCatalog _catalog;
  final int _pageSize;

  /// How long typing must pause before a search runs.
  final Duration typingPause;

  /// Kept apart from the state, so typing while the index is being prepared
  /// is not lost.
  String _text = '';
  String? _section;

  /// The number of the latest search request. An older one may still run,
  /// when its handler started before the newer event was dispatched; it then
  /// searches for nothing.
  int _latestRequest = 0;

  /// Asks for a search, which replaces any requested before.
  void _requestSearch({bool afterPause = false, bool more = false}) {
    add(
      _QuestionSearchRequested(
        number: ++_latestRequest,
        afterPause: afterPause,
        more: more,
      ),
    );
  }

  /// How many hits the shown results came from, to ask for the next page.
  int _loadedHitCount = 0;

  /// Whether [_text] is worth searching. One character matches nearly every
  /// question, so the search treats it as nothing typed.
  bool get _isSearchable => _text.trim().length >= 2;

  /// The codes of every question that matches the search as it is now, best
  /// first, not only the loaded ones: what a simulacro of the search draws
  /// from (ADR 0008).
  Future<List<String>> findAllMatchingCodes() {
    return _searchRepository.findAllQuestionCodes(
      _catalog,
      QuestionSearchQuery(text: _text, sections: {?_section}),
    );
  }

  Future<void> _onPreparationRequested(
    _QuestionSearchPreparationRequested event,
    Emitter<QuestionSearchState> emit,
  ) async {
    emit(const QuestionSearchPreparing());
    try {
      await _searchRepository.indexQuestions(_catalog);
    } catch (error) {
      emit(QuestionSearchPreparationFailure(error));
      return;
    }

    emit(
      QuestionSearchReady(
        text: _text,
        section: _section,
        status: _isSearchable
            ? QuestionSearchStatus.searching
            : QuestionSearchStatus.idle,
      ),
    );
    if (_isSearchable) {
      _requestSearch();
    }
  }

  void _onTextChanged(
    QuestionSearchTextChanged event,
    Emitter<QuestionSearchState> emit,
  ) {
    if (event.text == _text) {
      return;
    }
    _text = event.text;
    _startSearch(emit, afterPause: true);
  }

  void _onSectionChanged(
    QuestionSearchSectionChanged event,
    Emitter<QuestionSearchState> emit,
  ) {
    if (event.section == _section) {
      return;
    }
    _section = event.section;
    _startSearch(emit);
  }

  void _onMoreRequested(
    QuestionSearchMoreRequested event,
    Emitter<QuestionSearchState> emit,
  ) {
    final current = state;
    if (current is! QuestionSearchReady ||
        current.status != QuestionSearchStatus.done ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true));
    _requestSearch(more: true);
  }

  void _onRetried(
    QuestionSearchRetried event,
    Emitter<QuestionSearchState> emit,
  ) {
    switch (state) {
      case QuestionSearchPreparationFailure():
        add(const _QuestionSearchPreparationRequested());
      case QuestionSearchReady(status: QuestionSearchStatus.failure):
        _startSearch(emit);
      case _:
        return;
    }
  }

  /// Shows the new text and section at once, then searches.
  void _startSearch(
    Emitter<QuestionSearchState> emit, {
    bool afterPause = false,
  }) {
    final current = state;
    if (current is! QuestionSearchReady) {
      // Searched once the index is ready.
      return;
    }
    emit(
      current.copyWith(
        text: _text,
        section: () => _section,
        status: _isSearchable
            ? QuestionSearchStatus.searching
            : QuestionSearchStatus.idle,
        matches: _isSearchable ? null : const [],
        hasMore: _isSearchable ? null : false,
        isLoadingMore: false,
      ),
    );
    // Also when there is nothing to search: it cancels a search in progress,
    // without a pause.
    _requestSearch(afterPause: afterPause && _isSearchable);
  }

  Future<void> _onSearchRequested(
    _QuestionSearchRequested event,
    Emitter<QuestionSearchState> emit,
  ) async {
    if (event.afterPause && typingPause > Duration.zero) {
      await Future<void>.delayed(typingPause);
    }
    final current = state;
    if (emit.isDone ||
        event.number != _latestRequest ||
        current is! QuestionSearchReady ||
        !_isSearchable) {
      return;
    }

    final offset = event.more ? _loadedHitCount : 0;
    final QuestionSearchResults results;
    try {
      results = await _searchRepository.searchQuestions(
        _catalog,
        QuestionSearchQuery(
          text: _text,
          sections: {?_section},
          limit: _pageSize,
          offset: offset,
        ),
      );
    } catch (_) {
      if (!emit.isDone) {
        emit(
          current.copyWith(
            status: QuestionSearchStatus.failure,
            isLoadingMore: false,
          ),
        );
      }
      return;
    }
    if (emit.isDone) {
      return;
    }

    final matches = [
      for (final hit in results.hits)
        if (_catalog.byCode[hit.questionCode] case final question?)
          QuestionSearchMatch(
            question: question,
            prompt: hit.prompt,
            reference: hit.reference,
          ),
    ];
    _loadedHitCount = offset + results.hits.length;
    emit(
      QuestionSearchReady(
        text: _text,
        section: _section,
        status: QuestionSearchStatus.done,
        matches: event.more ? [...current.matches, ...matches] : matches,
        hasMore: results.hasMore,
      ),
    );
  }
}
