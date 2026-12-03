import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_configuration.dart';
import '../../app/widgets/load_failure_panel.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/practice_launches.dart';
import '../../practice/practice_page.dart';
import '../../practice/widgets/practice_section_selector.dart';
import '../bloc/question_search_bloc.dart';
import '../widgets/question_search_result_tile.dart';

class QuestionSearchView extends StatefulWidget {
  const QuestionSearchView({super.key});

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
      appBar: AppBar(
        title: TextField(
          key: const ValueKey('question-search-field'),
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: localizations.questionSearchFieldHint,
            border: InputBorder.none,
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
              Expanded(child: _QuestionSearchBody(state: state)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionSearchBody extends StatelessWidget {
  const _QuestionSearchBody({required this.state});

  final QuestionSearchState state;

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
            icon: const Icon(Icons.search_off),
            message: Text(localizations.questionSearchNoResults(text.trim())),
          ),
        ),
      final QuestionSearchReady ready => _QuestionSearchResults(state: ready),
    };
  }
}

class _QuestionSearchResults extends StatelessWidget {
  const _QuestionSearchResults({required this.state});

  final QuestionSearchReady state;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final matches = state.matches;

    return Stack(
      children: [
        AppContentFrame(
          heightFactor: 1,
          child: ListView.separated(
            key: const ValueKey('question-search-results'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: matches.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index == matches.length) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: state.isLoadingMore
                        ? const AppLoadingIndicator()
                        : FilledButton.tonal(
                            key: const ValueKey('question-search-load-more'),
                            onPressed: () => context
                                .read<QuestionSearchBloc>()
                                .add(const QuestionSearchMoreRequested()),
                            child: Text(localizations.questionSearchLoadMore),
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
