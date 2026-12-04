import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'answer_history.dart';
import 'cubit/answer_history_search_cubit.dart';
import 'view/history_view.dart';

/// The history: saved simulacros and every answer, in two tabs.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final store = context.read<QuestionProgressStore>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ExamHistoryCubit(
            watch: (limit) => store.watchExamResults(limit: limit),
          ),
        ),
        BlocProvider(
          create: (context) => AnswerHistorySearchCubit(
            questionSearch: context.read<QuestionSearch>(),
            catalog: catalog,
          ),
        ),
      ],
      child: HistoryView(catalog: catalog),
    );
  }
}
