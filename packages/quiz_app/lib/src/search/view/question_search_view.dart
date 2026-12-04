import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_illustrations.dart';
import '../../app/quiz_app_configuration.dart';
import '../../app/widgets/load_failure_panel.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/practice_launches.dart';
import '../../practice/practice_page.dart';
import '../../practice/widgets/practice_section_selector.dart';
import '../../practice_summary/practice_summary_page.dart';
import '../../simulacro_setup/searched_questions.dart';
import '../../simulacro_setup/simulacro_setup_page.dart';
import '../bloc/question_search_bloc.dart';
import '../widgets/question_search_result_tile.dart';

class QuestionSearchView extends StatefulWidget {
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
    final localizations = AppLocalizations.of(context);
    final sections = context.read<QuizAppConfiguration>().questionBank.sections;

    return Scaffold(
      appBar: AppTopBar(
        title: TextField(
          key: const ValueKey('question-search-field'),
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: UiKitTheme.of(context).typography.body,
          decoration: InputDecoration(
            hintText: localizations.questionSearchFieldHint,
            isDense: true,
            prefixIcon: const Icon(Icons.search, size: 20),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8 + 2,
            ),
          ),
          onChanged: (text) => context.read<QuestionSearchBloc>().add(
            QuestionSearchTextChanged(text),
          ),
        ),
        actions: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    key: const ValueKey('question-search-clear-button'),
                    tooltip: localizations.questionSearchClear,
                    onPressed: _clear,
                    icon: const Icon(Icons.close),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<QuestionSearchBloc, QuestionSearchState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sections.length > 1)
                PracticeSectionSelector(
                  sections: sections,
                  selectedSection: switch (state) {
                    QuestionSearchReady(:final section) => section,
                    _ => null,
                  },
                  onSectionSelected: (section) => context
                      .read<QuestionSearchBloc>()
                      .add(QuestionSearchSectionChanged(section)),
                ),
              Expanded(
                child: _QuestionSearchBody(
                  state: state,
                  catalog: widget.catalog,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionSearchBody extends StatelessWidget {
  const _QuestionSearchBody({required this.state, required this.catalog});

  final QuestionSearchState state;
  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final bloc = context.read<QuestionSearchBloc>();

    return switch (state) {
      QuestionSearchPreparing() => _Centered(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoadingIndicator(),
            const SizedBox(height: 16),
            Text(
              localizations.questionSearchPreparing,
              key: const ValueKey('question-search-preparing'),
            ),
          ],
        ),
      ),
      QuestionSearchPreparationFailure() => LoadFailurePanel(
        message: Text(localizations.questionSearchPreparationFailure),
        onRetry: () => bloc.add(const QuestionSearchRetried()),
      ),
      QuestionSearchReady(status: QuestionSearchStatus.idle) => _Centered(
        child: AppMessagePanel(
          illustration: QuizAppIllustrations.of(context).search,
          icon: const Icon(Icons.search),
          message: Text(localizations.questionSearchIdle),
        ),
      ),
      QuestionSearchReady(status: QuestionSearchStatus.failure) =>
        LoadFailurePanel(
          message: Text(localizations.questionSearchFailure),
          onRetry: () => bloc.add(const QuestionSearchRetried()),
        ),
      QuestionSearchReady(
        status: QuestionSearchStatus.searching,
        :final matches,
      )
          when matches.isEmpty =>
        const _Centered(child: AppLoadingIndicator()),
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
            message: Text(localizations.questionSearchNoResults(text.trim())),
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
    final localizations = AppLocalizations.of(context);
    final matches = state.matches;

    return Stack(
      children: [
        AppContentFrame(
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
                    key: const ValueKey('question-search-simulacro-button'),
                    kind: AppButtonKind.quiet,
                    // The results are stale while a new search runs.
                    onPressed: state.status == QuestionSearchStatus.done
                        ? () => _startSimulacro(context)
                        : null,
                    leading: const Icon(Icons.timer_outlined),
                    child: Text(localizations.questionSearchStartSimulacro),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  key: const ValueKey('question-search-results'),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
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
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: state.isLoadingMore
                              ? const AppLoadingIndicator()
                              : AppButton(
                                  kind: AppButtonKind.secondary,
                                  key: const ValueKey(
                                    'question-search-load-more',
                                  ),
                                  onPressed: () => context
                                      .read<QuestionSearchBloc>()
                                      .add(const QuestionSearchMoreRequested()),
                                  child: Text(
                                    localizations.questionSearchLoadMore,
                                  ),
                                ),
                        ),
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
        ),
        // The previous results stay while a new search runs.
        if (state.status == QuestionSearchStatus.searching)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }

  void _openQuestion(BuildContext context, Question question) {
    AppNavigator.push<void>(
      context,
      QuestionPracticePage(launch: newSingleQuestionLaunch(context, question)),
    );
  }

  /// Opens the simulacro setup with every question the search matched, not
  /// only the loaded ones (ADR 0008).
  Future<void> _startSimulacro(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final localizations = AppLocalizations.of(context);
    final List<String> codes;
    try {
      codes = await context.read<QuestionSearch>().findAllCodes(
        QuestionSearchQuery(text: state.text, sections: {?state.section}),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(localizations.questionSearchFailure)),
      );
      return;
    }
    if (!context.mounted) {
      return;
    }
    await AppNavigator.push<void>(
      context,
      SimulacroSetupPage(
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
