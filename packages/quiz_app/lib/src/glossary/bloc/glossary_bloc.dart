import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

part 'glossary_event.dart';
part 'glossary_state.dart';

/// Searches the terms of [Glossary] as the user types.
///
/// With nothing worth searching typed, the page lists every term from the
/// glossary itself, without the index. Each search first makes sure the index
/// is ready (cheap when the app already did it), and each change of text
/// drops the results of the search before.
final class GlossaryBloc extends Bloc<GlossaryEvent, GlossaryState> {
  GlossaryBloc({
    required this._glossarySearch,
    required this._glossary,
    this.typingPause = const Duration(milliseconds: 250),
    this._pageSize = 30,
  }) : assert(_pageSize > 0),
       super(GlossaryState()) {
    on<GlossaryTextChanged>(_onTextChanged);
    on<GlossaryMoreRequested>(_onMoreRequested);
    on<GlossaryRetried>(_onRetried);
    on<_GlossarySearchRequested>(
      _onSearchRequested,
      transformer: restartable(),
    );
  }

  final GlossarySearch _glossarySearch;
  final Glossary _glossary;
  final int _pageSize;

  /// How long typing must pause before a search runs.
  final Duration typingPause;

  /// How many hits the shown results came from, to ask for the next page.
  int _loadedHitCount = 0;

  /// Whether [text] is worth searching. One character matches nearly every
  /// term, so the search treats it as nothing typed.
  static bool _isSearchable(String text) => text.trim().length >= 2;

  void _onTextChanged(GlossaryTextChanged event, Emitter<GlossaryState> emit) {
    if (event.text == state.text) {
      return;
    }
    _startSearch(emit, text: event.text, afterPause: true);
  }

  void _onMoreRequested(
    GlossaryMoreRequested event,
    Emitter<GlossaryState> emit,
  ) {
    if (state.status != GlossaryStatus.done ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    add(const _GlossarySearchRequested(more: true));
  }

  void _onRetried(GlossaryRetried event, Emitter<GlossaryState> emit) {
    if (state.status == GlossaryStatus.failure) {
      _startSearch(emit, text: state.text);
    }
  }

  /// Shows the new text at once, then searches.
  void _startSearch(
    Emitter<GlossaryState> emit, {
    required String text,
    bool afterPause = false,
  }) {
    final searchable = _isSearchable(text);
    emit(
      state.copyWith(
        text: text,
        status: searchable ? GlossaryStatus.searching : GlossaryStatus.idle,
        matches: searchable ? null : const [],
        hasMore: searchable ? null : false,
        isLoadingMore: false,
      ),
    );
    // Also when there is nothing to search: it cancels a search in progress,
    // without a pause.
    add(_GlossarySearchRequested(afterPause: afterPause && searchable));
  }

  Future<void> _onSearchRequested(
    _GlossarySearchRequested event,
    Emitter<GlossaryState> emit,
  ) async {
    if (event.afterPause && typingPause > Duration.zero) {
      await Future<void>.delayed(typingPause);
    }
    final current = state;
    if (emit.isDone || !_isSearchable(current.text)) {
      return;
    }

    final offset = event.more ? _loadedHitCount : 0;
    final SearchResults<GlossarySearchHit> results;
    try {
      await _glossarySearch.ensureIndexed(_glossary);
      results = await _glossarySearch.search(
        GlossarySearchQuery(
          text: current.text,
          limit: _pageSize,
          offset: offset,
        ),
      );
    } catch (_) {
      if (!emit.isDone) {
        emit(
          current.copyWith(
            status: GlossaryStatus.failure,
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
        if (_glossary.termOf(hit.termId) case final term?)
          GlossaryMatch(
            term: term,
            name: hit.term,
            definition: hit.definition,
            alias: hit.alias,
          ),
    ];
    _loadedHitCount = offset + results.hits.length;
    emit(
      GlossaryState(
        text: current.text,
        status: GlossaryStatus.done,
        matches: event.more ? [...current.matches, ...matches] : matches,
        hasMore: results.hasMore,
      ),
    );
  }
}
