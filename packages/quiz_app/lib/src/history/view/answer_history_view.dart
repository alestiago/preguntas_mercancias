import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/launch/practice_launches.dart';
import '../../practice/practice_page.dart';
import '../../shared/state/paged_list_cubit.dart';
import '../../shared/widgets/async_state_view.dart';
import '../../shared/widgets/load_failure_panel.dart';
import '../answer_history.dart';
import '../cubit/answer_history_search_cubit.dart';
import '../widgets/answer_history_list.dart';

/// The answers tab of the history: every answer, newest first, or those to
/// the questions a search matches.
///
/// The search filters in the store, so its pages stay whole. The "Solo
/// falladas" filter only hides loaded answers, so it is view state. The tab
/// stays alive, so both survive switching tabs.
class AnswerHistoryView extends StatefulWidget {
  const AnswerHistoryView({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  State<AnswerHistoryView> createState() => _AnswerHistoryViewState();
}

class _AnswerHistoryViewState extends State<AnswerHistoryView>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();
  bool _onlyIncorrect = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<AnswerHistorySearchCubit>().textChanged('');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final localizations = AppLocalizations.of(context);
    final searchCubit = context.read<AnswerHistorySearchCubit>();
    final store = context.read<QuestionProgressStore>();

    return BlocBuilder<AnswerHistorySearchCubit, AnswerHistorySearchState>(
      builder: (context, search) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppContentFrame(
            style: const AppContentFrameStyle(
              padding: EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontalInset,
              ),
            ),
            child: AppTextField(
              key: const ValueKey('answer-history-search-field'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              semanticLabel: localizations.answerHistorySearchLabel,
              // One line: the field keeps the hint's height even with text.
              hint: Text(
                localizations.answerHistorySearchHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              leading: const Icon(Icons.search),
              trailing: ListenableBuilder(
                listenable: _searchController,
                builder: (context, _) => _searchController.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        key: const ValueKey('answer-history-search-clear'),
                        tooltip: localizations.answerHistorySearchClear,
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close),
                      ),
              ),
              onChanged: searchCubit.textChanged,
            ),
          ),
          // The answers of the search before stay while a new one runs.
          SizedBox(
            height: 2,
            child: search.status == AnswerHistorySearchStatus.searching
                ? const LinearProgressIndicator(minHeight: 2)
                : null,
          ),
          Expanded(
            child: search.status == AnswerHistorySearchStatus.failure
                ? LoadFailurePanel(
                    message: Text(localizations.answerHistorySearchFailure),
                    onRetry: searchCubit.retry,
                  )
                : BlocProvider(
                    // Each search watches its own answers from the first page.
                    key: ObjectKey(search.questionCodes),
                    create: (_) => AnswerHistoryCubit(
                      watch: (limit) => watchAnswerHistory(
                        store,
                        widget.catalog,
                        limit: limit,
                        questionCodes: search.questionCodes,
                      ),
                      pageSize: 100,
                    ),
                    child: _AnswerHistoryResults(
                      searchedText: search.questionCodes == null
                          ? null
                          : search.text.trim(),
                      onlyIncorrect: _onlyIncorrect,
                      onOnlyIncorrectChanged: (onlyIncorrect) =>
                          setState(() => _onlyIncorrect = onlyIncorrect),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AnswerHistoryResults extends StatelessWidget {
  const _AnswerHistoryResults({
    required this.searchedText,
    required this.onlyIncorrect,
    required this.onOnlyIncorrectChanged,
  });

  /// The text whose matches show, or null when every answer shows.
  final String? searchedText;
  final bool onlyIncorrect;
  final ValueChanged<bool> onOnlyIncorrectChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final cubit = context.read<AnswerHistoryCubit>();
    final searchedText = this.searchedText;

    return BlocBuilder<
      AnswerHistoryCubit,
      AsyncState<PagedList<AnswerHistoryEntry>>
    >(
      builder: (context, state) => AsyncStateView(
        state: state,
        failureMessage: Text(localizations.answerHistoryLoadFailure),
        onRetry: cubit.retry,
        builder: (context, history) => history.items.isEmpty
            ? AppMessagePanel(
                icon: Icon(
                  searchedText == null ? Icons.history : Icons.search_off,
                ),
                message: Text(
                  searchedText == null
                      ? localizations.answerHistoryEmpty
                      : localizations.answerHistorySearchNoResults(
                          searchedText,
                        ),
                ),
              )
            : AnswerHistoryList(
                sections: groupAnswerHistoryByDay(
                  onlyIncorrect
                      ? history.items.where((entry) => !entry.answer.isCorrect)
                      : history.items,
                ),
                hasMore: history.hasMore,
                isLoadingMore: history.isLoadingMore,
                onlyIncorrect: onlyIncorrect,
                onOnlyIncorrectChanged: onOnlyIncorrectChanged,
                emptyMessage: searchedText == null
                    ? null
                    : Text(
                        localizations.answerHistorySearchNoIncorrect(
                          searchedText,
                        ),
                      ),
                onLoadMore: cubit.loadMore,
                onQuestionSelected: (question) =>
                    _openQuestionPractice(context, question),
              ),
      ),
    );
  }

  void _openQuestionPractice(BuildContext context, Question question) {
    AppNavigator.push<void>(
      context,
      PracticePage(launch: newSingleQuestionLaunch(context, question)),
    );
  }
}
