import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'bloc/question_search_bloc.dart';
import 'view/question_search_view.dart';

/// Search the questions of [catalog] by code, prompt, answers or law.
class QuestionSearchPage extends StatelessWidget {
  const QuestionSearchPage({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QuestionSearchBloc(
        questionSearch: context.read<QuestionSearch>(),
        catalog: catalog,
      ),
      child: QuestionSearchView(catalog: catalog),
    );
  }
}
