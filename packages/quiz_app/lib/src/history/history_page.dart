import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'bloc/answer_history_bloc.dart';
import 'bloc/exam_history_bloc.dart';
import 'view/history_view.dart';

/// The history: saved simulacros and every answer, in two tabs.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ExamHistoryBloc(
            questionProgressStore: context.read<QuestionProgressStore>(),
          ),
        ),
        BlocProvider(
          create: (context) => AnswerHistoryBloc(
            questionProgressStore: context.read<QuestionProgressStore>(),
            catalog: catalog,
          ),
        ),
      ],
      child: HistoryView(catalog: catalog),
    );
  }
}
