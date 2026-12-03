import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../app/widgets/load_failure_panel.dart';
import '../practice/practice_summary.dart';
import '../practice_summary/practice_summary_page.dart';
import 'cubit/exam_result_cubit.dart';

/// A saved simulacro, shown on the same page as when it finished.
class ExamResultPage extends StatelessWidget {
  const ExamResultPage({
    super.key,
    required this.result,
    required this.catalog,
  });

  final ExamResultRecord result;
  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExamResultCubit(
        questionProgressStore: context.read<QuestionProgressStore>(),
        catalog: catalog,
        result: result,
      )..load(),
      child: BlocBuilder<ExamResultCubit, AsyncState<PracticeSummary>>(
        builder: (context, state) => switch (state) {
          AsyncData(value: final summary) => PracticeSummaryPage(
            summary: summary,
            returnDestination: PracticeSummaryReturnDestination.answerHistory,
            exam: _examOfResult(context, result),
          ),
          AsyncLoading() => const _ExamResultScaffold(
            child: AppLoadingIndicator(),
          ),
          AsyncFailure() => _ExamResultScaffold(
            child: LoadFailurePanel(
              message: Text(AppLocalizations.of(context).examResultLoadFailure),
              onRetry: () => context.read<ExamResultCubit>().load(),
            ),
          ),
        },
      ),
    );
  }
}

/// The exam [result] followed, or null if the app no longer has it.
ExamSpecification? _examOfResult(
  BuildContext context,
  ExamResultRecord result,
) {
  return context
      .read<QuizAppConfiguration>()
      .questionBank
      .exams
      .where((exam) => exam.id == result.examId)
      .firstOrNull;
}

class _ExamResultScaffold extends StatelessWidget {
  const _ExamResultScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).practiceSummaryTitle),
      ),
      body: SafeArea(child: child),
    );
  }
}
