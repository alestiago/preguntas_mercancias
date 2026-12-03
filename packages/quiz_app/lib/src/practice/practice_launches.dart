import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../app/quiz_app_configuration.dart';
import '../settings/bloc/settings_bloc.dart';
import 'practice_launch.dart';

// Launches that any screen can start, with answers shuffled as the settings
// say.

/// A new simulacro of the app's main exam, drawn from [catalog].
PracticeLaunch newSimulacroLaunch(
  BuildContext context,
  QuestionCatalog catalog,
) {
  final exam = context.read<QuizAppConfiguration>().mainExam;
  return practiceLaunchFactory.simulacro(
    exam: exam,
    questions: drawExamQuestions(exam, catalog, random: context.read<Random>()),
    shuffleAnswers: _shuffleAnswers(context),
  );
}

/// Practice of [question] on its own, such as one picked from the history.
PracticeLaunch newSingleQuestionLaunch(
  BuildContext context,
  Question question,
) {
  return practiceLaunchFactory.singleQuestion(
    question: question,
    shuffleAnswers: _shuffleAnswers(context),
  );
}

bool _shuffleAnswers(BuildContext context) {
  return context.read<SettingsBloc>().state.answerShuffleEnabled;
}
