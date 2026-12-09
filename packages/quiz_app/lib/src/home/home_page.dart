import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;

import '../app/load_question_catalog.dart';
import 'bloc/home_bloc.dart';
import 'view/home_view.dart';
import '../navigation/app_page.dart';

class HomePage extends StatelessWidget implements AppPage {
  const HomePage({super.key, required this.loadQuestionCatalog});

  final LoadQuestionCatalog loadQuestionCatalog;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.home;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(
        loadQuestionCatalog: loadQuestionCatalog,
        questionProgressStore: context.read<QuestionProgressStore>(),
      )..add(const HomeStarted()),
      child: const HomeView(),
    );
  }
}
