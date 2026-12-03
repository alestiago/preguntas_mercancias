import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/widgets/load_failure_panel.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/practice_launch.dart';
import '../../practice/practice_page.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../bloc/answer_history_bloc.dart';
import '../widgets/answer_history_list.dart';

/// The answers tab of the history: every answer, newest first.
class AnswerHistoryView extends StatelessWidget {
  const AnswerHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return BlocBuilder<AnswerHistoryBloc, AnswerHistoryState>(
      builder: (context, state) => switch (state) {
        AnswerHistoryLoading() => const AppLoadingIndicator(),
        AnswerHistoryFailure() => LoadFailurePanel(
          message: Text(localizations.answerHistoryLoadFailure),
          onRetry: () => context.read<AnswerHistoryBloc>().add(
            const AnswerHistoryRetried(),
          ),
        ),
        AnswerHistoryEmpty() => AppMessagePanel(
          icon: const Icon(Icons.history),
          message: Text(localizations.answerHistoryEmpty),
        ),
        AnswerHistoryLoaded(
          :final sections,
          :final hasMore,
          :final isLoadingMore,
          :final onlyIncorrect,
        ) =>
          AnswerHistoryList(
            sections: sections,
            hasMore: hasMore,
            isLoadingMore: isLoadingMore,
            onlyIncorrect: onlyIncorrect,
            onOnlyIncorrectChanged: (onlyIncorrect) => context
                .read<AnswerHistoryBloc>()
                .add(AnswerHistoryFilterChanged(onlyIncorrect: onlyIncorrect)),
            onLoadMore: () => context.read<AnswerHistoryBloc>().add(
              const AnswerHistoryMoreRequested(),
            ),
            onQuestionSelected: (question) =>
                _openQuestionPractice(context, question),
          ),
      },
    );
  }

  void _openQuestionPractice(BuildContext context, Question question) {
    final shuffleAnswers = context
        .read<SettingsBloc>()
        .state
        .answerShuffleEnabled;

    AppNavigator.push<void>(
      context,
      QuestionPracticePage(
        launch: practiceLaunchFactory.singleQuestion(
          question: question,
          shuffleAnswers: shuffleAnswers,
        ),
      ),
    );
  }
}
