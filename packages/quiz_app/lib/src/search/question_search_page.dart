import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:search_repository/search_repository.dart';

import 'bloc/question_search_bloc.dart';
import 'view/question_search_view.dart';
import '../navigation/app_page.dart';

/// Search the questions of [catalog] by code, prompt, answers or law.
class QuestionSearchPage extends StatelessWidget implements AppPage {
  const QuestionSearchPage({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.questionSearch;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QuestionSearchBloc(
        searchRepository: context.read<SearchRepository>(),
        catalog: catalog,
      ),
      child: QuestionSearchView(catalog: catalog),
    );
  }
}
