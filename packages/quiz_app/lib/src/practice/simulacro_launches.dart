import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../app/quiz_app_configuration.dart';
import '../settings/bloc/settings_bloc.dart';
import 'practice_launch.dart';

/// A new simulacro of the app's main exam, drawn from [catalog], with answers
/// shuffled as the settings say.
PracticeLaunch newSimulacroLaunch(
  BuildContext context,
  QuestionCatalog catalog,
) {
  final exam = context.read<QuizAppConfiguration>().mainExam;
  return practiceLaunchFactory.simulacro(
    exam: exam,
    questions: drawExamQuestions(exam, catalog, random: context.read<Random>()),
    shuffleAnswers: context.read<SettingsBloc>().state.answerShuffleEnabled,
  );
}
