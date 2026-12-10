import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_illustrations.dart';
import '../../exam_attempts/widgets/pending_exam_attempt_card.dart';
import '../../navigation/app_navigator.dart';
import '../../shared/state/paged_list_cubit.dart';
import '../../shared/widgets/async_state_view.dart';
import '../../exam_setup/exam_setup_page.dart';
import '../answer_history.dart';
import '../exam_result_page.dart';
import '../widgets/exam_history_list.dart';

/// The simulacros tab of the history: every finished simulacro, newest first.
class ExamHistoryView extends StatelessWidget {
  /// Finds the button that starts a simulacro when there is none yet in tests.
  @visibleForTesting
  static const startExamButtonKey = ValueKey('exam-history-start-exam-button');

  const ExamHistoryView({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<
      ExamHistoryCubit,
      AsyncState<PagedList<ExamResultRecord>>
    >(
      builder: (context, state) => AsyncStateView(
        state: state,
        failureMessage: Text(l10n.examHistoryLoadFailure),
        onRetry: context.read<ExamHistoryCubit>().retry,
        builder: (context, history) => history.items.isEmpty
            ? _empty(context)
            : ExamHistoryList(
                header: _inProgress(context),
                results: history.items,
                hasMore: history.hasMore,
                isLoadingMore: history.isLoadingMore,
                onLoadMore: context.read<ExamHistoryCubit>().loadMore,
                onResultSelected: (result) => _openResult(context, result),
              ),
      ),
    );
  }

  /// No simulacro finished yet.
  ///
  /// "From now on" matters: simulacros taken before they were saved can't be
  /// recovered, and users would think the app lost them.
  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _inProgress(context),
        Expanded(
          child: AppMessagePanel(
            illustration: QuizAppIllustrations.of(context).emptyExamHistory,
            icon: const Icon(Icons.fact_check_outlined),
            message: Text(l10n.examHistoryEmpty),
            action: AppButton(
              key: ExamHistoryView.startExamButtonKey,
              onPressed: () => _startSimulacro(context),
              child: Text(l10n.examHistoryStartExam),
            ),
          ),
        ),
      ],
    );
  }

  /// The simulacro in progress, if any. Continuing it replaces the history,
  /// so its summary goes home, like a new one.
  Widget _inProgress(BuildContext context) {
    return AppContentFrame(
      heightFactor: 1,
      child: PendingExamAttemptSection(
        catalog: catalog,
        title: Text(AppLocalizations.of(context).examHistoryInProgressTitle),
        replacesRoute: true,
        padding: const EdgeInsets.fromLTRB(
          AppLayout.pageHorizontalInset,
          16,
          AppLayout.pageHorizontalInset,
          8,
        ),
      ),
    );
  }

  void _openResult(BuildContext context, ExamResultRecord result) {
    AppNavigator.push<void>(
      context,
      ExamResultPage(result: result, catalog: catalog),
    );
  }

  /// Replaces the history, so the summary's "Volver al inicio" goes home.
  void _startSimulacro(BuildContext context) {
    AppNavigator.replace<void, void>(context, ExamSetupPage(catalog: catalog));
  }
}
