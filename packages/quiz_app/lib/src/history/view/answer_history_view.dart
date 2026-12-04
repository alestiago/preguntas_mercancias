import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/launch/practice_launches.dart';
import '../../practice/practice_page.dart';
import '../../shared/state/paged_list_cubit.dart';
import '../../shared/widgets/async_state_view.dart';
import '../answer_history.dart';
import '../widgets/answer_history_list.dart';

/// The answers tab of the history: every answer, newest first.
///
/// The "Solo falladas" filter only hides loaded answers, so it is view state.
/// The tab stays alive, so the filter survives switching tabs.
class AnswerHistoryView extends StatefulWidget {
  const AnswerHistoryView({super.key});

  @override
  State<AnswerHistoryView> createState() => _AnswerHistoryViewState();
}

class _AnswerHistoryViewState extends State<AnswerHistoryView>
    with AutomaticKeepAliveClientMixin {
  bool _onlyIncorrect = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final localizations = AppLocalizations.of(context);
    final cubit = context.read<AnswerHistoryCubit>();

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
                icon: const Icon(Icons.history),
                message: Text(localizations.answerHistoryEmpty),
              )
            : AnswerHistoryList(
                sections: groupAnswerHistoryByDay(
                  _onlyIncorrect
                      ? history.items.where((entry) => !entry.answer.isCorrect)
                      : history.items,
                ),
                hasMore: history.hasMore,
                isLoadingMore: history.isLoadingMore,
                onlyIncorrect: _onlyIncorrect,
                onOnlyIncorrectChanged: (onlyIncorrect) =>
                    setState(() => _onlyIncorrect = onlyIncorrect),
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
      QuestionPracticePage(launch: newSingleQuestionLaunch(context, question)),
    );
  }
}
