import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/widgets/load_failure_panel.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/practice_page.dart';
import '../../practice/simulacro_launches.dart';
import '../bloc/exam_history_bloc.dart';
import '../exam_result_page.dart';
import '../widgets/exam_history_list.dart';

/// The simulacros tab of the history: every finished simulacro, newest first.
class ExamHistoryView extends StatelessWidget {
  const ExamHistoryView({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return BlocBuilder<ExamHistoryBloc, ExamHistoryState>(
      builder: (context, state) => switch (state) {
        ExamHistoryLoading() => const AppLoadingIndicator(),
        ExamHistoryFailure() => LoadFailurePanel(
          message: Text(localizations.examHistoryLoadFailure),
          onRetry: () =>
              context.read<ExamHistoryBloc>().add(const ExamHistoryRetried()),
        ),
        // "From now on" matters: simulacros taken before they were saved
        // can't be recovered, and users would think the app lost them.
        ExamHistoryEmpty() => AppMessagePanel(
          icon: const Icon(Icons.fact_check_outlined),
          message: Text(localizations.examHistoryEmpty),
          action: FilledButton(
            key: const ValueKey('exam-history-start-exam-button'),
            onPressed: () => _startSimulacro(context),
            child: Text(localizations.examHistoryStartExam),
          ),
        ),
        ExamHistoryLoaded(
          :final results,
          :final hasMore,
          :final isLoadingMore,
        ) =>
          ExamHistoryList(
            results: results,
            hasMore: hasMore,
            isLoadingMore: isLoadingMore,
            onLoadMore: () => context.read<ExamHistoryBloc>().add(
              const ExamHistoryMoreRequested(),
            ),
            onResultSelected: (result) => _openResult(context, result),
          ),
      },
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
    AppNavigator.replace<void, void>(
      context,
      QuestionPracticePage(launch: newSimulacroLaunch(context, catalog)),
    );
  }
}
