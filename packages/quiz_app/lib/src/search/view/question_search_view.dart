import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_configuration.dart';
import '../../app/quiz_app_illustrations.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/launch/practice_launches.dart';
import '../../practice/practice_page.dart';
import '../../practice/summary/practice_summary_page.dart';
import '../../practice/widgets/practice_section_selector.dart';
import '../../shared/widgets/load_failure_panel.dart';
import '../../shared/widgets/load_more_button.dart';
import '../../exam_setup/searched_questions.dart';
import '../../exam_setup/exam_setup_page.dart';
import '../bloc/question_search_bloc.dart';
import '../widgets/question_search_field.dart';
import '../widgets/question_search_result_tile.dart';

class QuestionSearchView extends StatefulWidget {
  /// Finds the search field in tests.
  static const searchFieldKey = ValueKey('question-search-field');

  /// Finds the button that empties the search in tests.
  @visibleForTesting
  static const clearButtonKey = ValueKey('question-search-clear-button');

  /// Finds the button that starts a simulacro with the matches in tests.
  static const simulacroButtonKey = ValueKey(
    'question-search-simulacro-button',
  );

  /// Finds the list of results in tests.
  static const resultsKey = ValueKey('question-search-results');

  /// Finds the section chips in tests.
  @visibleForTesting
  static const sectionSelectorKey = ValueKey('question-search-sections');

  const QuestionSearchView({super.key, required this.catalog});

  /// The questions searched, to start a simulacro of the matches.
  final QuestionCatalog catalog;

  @override
  State<QuestionSearchView> createState() => _QuestionSearchViewState();
}

class _QuestionSearchViewState extends State<QuestionSearchView> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Empties the field and puts the cursor back in it, to type a new search.
  void _clear() {
    _controller.clear();
    _focusNode.requestFocus();
    context.read<QuestionSearchBloc>().add(const QuestionSearchTextChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = context.read<QuizAppConfiguration>().questionBank.sections;
    final location = AppSearchLayout.resolve(
      context,
      AppSearchLocation.adaptive,
    );
    final field = _SearchField(
      controller: _controller,
      focusNode: _focusNode,
      onClear: _clear,
    );
    final filters = sections.length > 1
        ? _SectionFilters(sections: sections)
        : null;
    const gap = SizedBox(height: AppSpacing.space8);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.questionSearchTitle)),
      body: SafeArea(
        child: AppSearchLayout(
          location: location,
          isSearching: context.select(
            (QuestionSearchBloc bloc) => switch (bloc.state) {
              QuestionSearchReady(status: QuestionSearchStatus.searching) =>
                true,
              _ => false,
            },
          ),
          // The chips scroll to the bar's edges, so only the field is inset.
          style: const AppSearchLayoutStyle(
            barPadding: EdgeInsets.symmetric(vertical: AppSpacing.space8),
          ),
          // The section chips go between the field and the results, so they
          // follow it: above the field at the bottom, below it at the top.
          // ui_kit gets a slot for them when a second screen needs one.
          field: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (filters != null && location == AppSearchLocation.bottom) ...[
                filters,
                gap,
              ],
              field,
              if (filters != null && location == AppSearchLocation.top) ...[
                gap,
                filters,
              ],
            ],
          ),
          child: BlocBuilder<QuestionSearchBloc, QuestionSearchState>(
            // Until a search has matches to show, what was there stays (the
            // help, or the last search's results or message), under the
            // field's progress bar.
            buildWhen: (_, state) => !_isWaitingForMatches(state),
            builder: (context, state) =>
                _QuestionSearchBody(state: state, catalog: widget.catalog),
          ),
        ),
      ),
    );
  }
}

/// The search field, inset from the page's edges, with a button that
/// empties it while it has text.
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: QuestionSearchField(
        fieldKey: QuestionSearchView.searchFieldKey,
        controller: controller,
        focusNode: focusNode,
        hint: l10n.questionSearchFieldHint,
        trailing: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  key: QuestionSearchView.clearButtonKey,
                  tooltip: l10n.questionSearchClear,
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
        ),
        onChanged: (text) => context.read<QuestionSearchBloc>().add(
          QuestionSearchTextChanged(text),
        ),
      ),
    );
  }
}

/// Chips that limit the search to one of [sections].
class _SectionFilters extends StatelessWidget {
  const _SectionFilters({required this.sections});

  final List<QuestionSection> sections;

  @override
  Widget build(BuildContext context) {
    final selectedSection = context.select(
      (QuestionSearchBloc bloc) => switch (bloc.state) {
        QuestionSearchReady(:final section) => section,
        _ => null,
      },
    );

    return PracticeSectionSelector(
      key: QuestionSearchView.sectionSelectorKey,
      sections: sections,
      selectedSection: selectedSection,
      onSectionSelected: (section) => context.read<QuestionSearchBloc>().add(
        QuestionSearchSectionChanged(section),
      ),
    );
  }
}

bool _isWaitingForMatches(QuestionSearchState state) => switch (state) {
  QuestionSearchReady(status: QuestionSearchStatus.searching, :final matches) =>
    matches.isEmpty,
  _ => false,
};

class _QuestionSearchBody extends StatelessWidget {
  const _QuestionSearchBody({required this.state, required this.catalog});

  final QuestionSearchState state;
  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<QuestionSearchBloc>();

    return switch (state) {
      QuestionSearchPreparing() => _Centered(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoadingIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.questionSearchPreparing,
              key: const ValueKey('question-search-preparing'),
            ),
          ],
        ),
      ),
      QuestionSearchPreparationFailure() => LoadFailurePanel(
        message: Text(l10n.questionSearchPreparationFailure),
        onRetry: () => bloc.add(const QuestionSearchRetried()),
      ),
      QuestionSearchReady(status: QuestionSearchStatus.idle) => _Centered(
        child: AppMessagePanel(
          illustration: QuizAppIllustrations.of(context).search,
          icon: const Icon(Icons.search),
          message: Text(l10n.questionSearchIdle),
        ),
      ),
      QuestionSearchReady(status: QuestionSearchStatus.failure) =>
        LoadFailurePanel(
          message: Text(l10n.questionSearchFailure),
          onRetry: () => bloc.add(const QuestionSearchRetried()),
        ),
      // Only when the page opens on a search: nothing was there to keep.
      _ when _isWaitingForMatches(state) => const SizedBox.shrink(),
      QuestionSearchReady(
        status: QuestionSearchStatus.done,
        :final matches,
        :final text,
      )
          when matches.isEmpty =>
        _Centered(
          child: AppMessagePanel(
            illustration: QuizAppIllustrations.of(context).search,
            icon: const Icon(Icons.search_off),
            message: Text(l10n.questionSearchNoResults(text.trim())),
          ),
        ),
      final QuestionSearchReady ready => _QuestionSearchResults(
        state: ready,
        catalog: catalog,
      ),
    };
  }
}

class _QuestionSearchResults extends StatelessWidget {
  const _QuestionSearchResults({required this.state, required this.catalog});

  final QuestionSearchReady state;
  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matches = state.matches;

    return AppContentFrame(
      heightFactor: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.pageHorizontalInset,
              AppSpacing.space4,
              AppLayout.pageHorizontalInset,
              AppSpacing.space4,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                key: QuestionSearchView.simulacroButtonKey,
                kind: AppButtonKind.quiet,
                // The results are stale while a new search runs.
                onPressed: state.status == QuestionSearchStatus.done
                    ? () => _startSimulacro(context)
                    : null,
                leading: const Icon(Icons.timer_outlined),
                child: Text(l10n.questionSearchStartSimulacro),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              key: QuestionSearchView.resultsKey,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: matches.length + (state.hasMore ? 1 : 0),
              separatorBuilder: (context, _) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppLayout.pageHorizontalInset,
                ),
                child: SizedBox(
                  height: AppLayout.hairline,
                  child: ColoredBox(
                    color: UiKitTheme.of(context).colors.outline,
                  ),
                ),
              ),
              itemBuilder: (context, index) {
                if (index == matches.length) {
                  return LoadMoreButton(
                    key: const ValueKey('question-search-load-more'),
                    isLoading: state.isLoadingMore,
                    onPressed: () => context.read<QuestionSearchBloc>().add(
                      const QuestionSearchMoreRequested(),
                    ),
                    label: Text(l10n.questionSearchLoadMore),
                  );
                }
                final match = matches[index];
                return QuestionSearchResultTile(
                  match: match,
                  onTap: () => _openQuestion(context, match.question),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openQuestion(BuildContext context, Question question) {
    AppNavigator.push<void>(
      context,
      PracticePage(launch: newSingleQuestionLaunch(context, question)),
    );
  }

  /// Opens the simulacro setup with every question the search matched, not
  /// only the loaded ones (ADR 0008).
  Future<void> _startSimulacro(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final List<String> codes;
    try {
      codes = await context.read<QuestionSearchBloc>().findAllMatchingCodes();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.questionSearchFailure)),
      );
      return;
    }
    if (!context.mounted) {
      return;
    }
    await AppNavigator.push<void>(
      context,
      ExamSetupPage(
        catalog: catalog,
        searchedQuestions: SearchedQuestions(
          text: state.text.trim(),
          questions: [for (final code in codes) ?catalog.byCode[code]],
        ),
        summaryReturnDestination: PracticeSummaryReturnDestination.search,
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
        vertical: 32,
      ),
      child: Center(child: child),
    );
  }
}
