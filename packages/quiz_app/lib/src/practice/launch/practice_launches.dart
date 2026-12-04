import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../settings/bloc/settings_bloc.dart';
import 'practice_launch.dart';

// Launches that any screen can start, with answers shuffled as the settings
// say.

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
