import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../practice/launch/exam_origin.dart';
import '../practice/summary/practice_summary.dart';
import '../practice/summary/practice_summary_page.dart';
import '../shared/exam_settings.dart';
import '../shared/widgets/load_failure_panel.dart';
import 'cubit/exam_result_cubit.dart';
import '../navigation/app_page.dart';

/// A saved simulacro, shown on the same page as when it finished.
class ExamResultPage extends StatelessWidget implements AppPage {
  const ExamResultPage({
    super.key,
    required this.result,
    required this.catalog,
  });

  final ExamResultRecord result;
  final QuestionCatalog catalog;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.examResult;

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
            exam: examOfResult(context.read<QuizAppConfiguration>(), result),
            origin: ExamOrigin.ofResult(result.settings),
            result: result,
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

class _ExamResultScaffold extends StatelessWidget {
  const _ExamResultScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: Text(AppLocalizations.of(context).practiceSummaryTitle),
      ),
      body: SafeArea(child: child),
    );
  }
}
