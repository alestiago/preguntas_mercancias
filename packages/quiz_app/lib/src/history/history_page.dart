import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:search_repository/search_repository.dart';

import 'answer_history.dart';
import 'cubit/answer_history_search_cubit.dart';
import 'view/history_view.dart';
import '../navigation/app_page.dart';

/// The history: saved simulacros and every answer, in two tabs.
class HistoryPage extends StatelessWidget implements AppPage {
  const HistoryPage({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.history;

  @override
  Widget build(BuildContext context) {
    final exams = context.read<ExamRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ExamHistoryCubit(
            watch: (limit) => exams.watchExamResults(limit: limit),
          ),
        ),
        BlocProvider(
          create: (context) => AnswerHistorySearchCubit(
            searchRepository: context.read<SearchRepository>(),
            catalog: catalog,
          ),
        ),
      ],
      child: HistoryView(catalog: catalog),
    );
  }
}
