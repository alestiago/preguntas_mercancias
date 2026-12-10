import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:search_repository/search_repository.dart';

import 'bloc/home_bloc.dart';
import 'view/home_view.dart';
import '../navigation/app_page.dart';

class HomePage extends StatelessWidget implements AppPage {
  const HomePage({super.key});

  @override
  AnalyticsScreen get screen => AnalyticsScreen.home;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(
        questionBank: context.read<QuestionBankRepository>(),
        studyProgressRepository: context.read<StudyProgressRepository>(),
        searchRepository: context.read<SearchRepository>(),
      )..add(const HomeStarted()),
      child: const HomeView(),
    );
  }
}
