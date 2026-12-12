import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_illustrations.dart';
import '../../shared/widgets/load_failure_panel.dart';
import '../../shared/widgets/load_more_button.dart';
import '../bloc/glossary_bloc.dart';
import '../glossary_alphabet.dart';
import '../widgets/glossary_letter_header.dart';
import '../widgets/glossary_search_result_tile.dart';
import '../widgets/glossary_term_sheet.dart';
import '../widgets/glossary_term_tile.dart';

class GlossaryView extends StatefulWidget {
  /// Finds the search field in tests.
  static const searchFieldKey = ValueKey('glossary-search-field');

  /// Finds the button that empties the search in tests.
  @visibleForTesting
  static const searchClearButtonKey = ValueKey('glossary-search-clear-button');

  /// Finds the alphabet that jumps to a letter in tests.
  @visibleForTesting
  static const alphabetKey = ValueKey('glossary-alphabet');

  const GlossaryView({super.key, required this.glossary});

  final Glossary glossary;

  @override
  State<GlossaryView> createState() => _GlossaryViewState();
}

class _GlossaryViewState extends State<GlossaryView> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final _alphabet = glossaryAlphabet(widget.glossary);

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
    context.read<GlossaryBloc>().add(const GlossaryTextChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.glossaryTitle)),
      body: SafeArea(
        child: AppSearchLayout(
          isSearching: context.select(
            (GlossaryBloc bloc) =>
                bloc.state.status == GlossaryStatus.searching,
          ),
          field: AppTextField(
            key: GlossaryView.searchFieldKey,
            controller: _controller,
            focusNode: _focusNode,
            textInputAction: TextInputAction.search,
            semanticLabel: l10n.glossarySearchFieldHint,
            hint: Text(
              l10n.glossarySearchFieldHint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leading: const Icon(Icons.search),
            trailing: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _controller.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      key: GlossaryView.searchClearButtonKey,
                      tooltip: l10n.glossarySearchClear,
                      onPressed: _clear,
                      icon: const Icon(Icons.close),
                    ),
            ),
            onChanged: (text) =>
                context.read<GlossaryBloc>().add(GlossaryTextChanged(text)),
          ),
          child: BlocBuilder<GlossaryBloc, GlossaryState>(
            // Until a search has matches to show, what was there stays (the
            // A–Z list, or the last search's results or message), under the
            // field's progress bar.
            buildWhen: (_, state) => !_isWaitingForMatches(state),
            builder: (context, state) =>
                _GlossaryBody(state: state, alphabet: _alphabet),
          ),
        ),
      ),
    );
  }
}

bool _isWaitingForMatches(GlossaryState state) =>
    state.status == GlossaryStatus.searching && state.matches.isEmpty;

class _GlossaryBody extends StatelessWidget {
  const _GlossaryBody({required this.state, required this.alphabet});

  final GlossaryState state;
  final List<GlossaryLetter> alphabet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return switch (state) {
      GlossaryState(status: GlossaryStatus.idle) => _Alphabet(
        alphabet: alphabet,
      ),
      GlossaryState(status: GlossaryStatus.failure) => LoadFailurePanel(
        message: Text(l10n.glossarySearchFailure),
        onRetry: () =>
            context.read<GlossaryBloc>().add(const GlossaryRetried()),
      ),
      // Only when the page opens on a search: nothing was there to keep.
      _ when _isWaitingForMatches(state) => const SizedBox.shrink(),
      GlossaryState(status: GlossaryStatus.done, :final matches, :final text)
          when matches.isEmpty =>
        _Centered(
          child: AppMessagePanel(
            illustration: QuizAppIllustrations.of(context).search,
            icon: const Icon(Icons.search_off),
            message: Text(l10n.glossarySearchNoResults(text.trim())),
          ),
        ),
      _ => _Results(state: state),
    };
  }
}

/// Every term, A–Z, under a header for each letter that stays on top while
/// its terms scroll.
class _Alphabet extends StatelessWidget {
  const _Alphabet({required this.alphabet});

  final List<GlossaryLetter> alphabet;

  @override
  Widget build(BuildContext context) {
    return AppContentFrame(
      heightFactor: 1,
      child: CustomScrollView(
        key: GlossaryView.alphabetKey,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          for (final letter in alphabet)
            SliverStickyHeader(
              header: GlossaryLetterHeader(letter: letter.letter),
              sliver: SliverList.separated(
                itemCount: letter.terms.length,
                separatorBuilder: (context, _) => const _Hairline(),
                itemBuilder: (context, index) {
                  final term = letter.terms[index];
                  return GlossaryTermTile(
                    term: term,
                    onTap: () => GlossaryTermSheet.show(context, term),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.space24)),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state});

  final GlossaryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matches = state.matches;

    return AppContentFrame(
      heightFactor: 1,
      child: ListView.separated(
        key: const ValueKey('glossary-search-results'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: matches.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (context, _) => const _Hairline(),
        itemBuilder: (context, index) {
          if (index == matches.length) {
            return LoadMoreButton(
              key: const ValueKey('glossary-search-load-more'),
              isLoading: state.isLoadingMore,
              onPressed: () => context.read<GlossaryBloc>().add(
                const GlossaryMoreRequested(),
              ),
              label: Text(l10n.glossarySearchLoadMore),
            );
          }
          final match = matches[index];
          return GlossarySearchResultTile(
            match: match,
            onTap: () => GlossaryTermSheet.show(context, match.term),
          );
        },
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: SizedBox(
        height: AppLayout.hairline,
        child: ColoredBox(color: UiKitTheme.of(context).colors.outline),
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
