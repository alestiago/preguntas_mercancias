import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

import 'bloc/practice_bloc.dart';
import 'launch/practice_launch.dart';
import 'session/practice_session_clock.dart';
import 'summary/practice_summary_page.dart';
import 'view/question_practice_view.dart';

class QuestionPracticePage extends StatefulWidget {
  const QuestionPracticePage({
    super.key,
    required this.launch,
    this.sessionClock,
    this.summaryReturnDestination = PracticeSummaryReturnDestination.home,
  });

  final PracticeLaunch launch;
  final PracticeSessionClock? sessionClock;

  /// Where the summary goes back to, for a session that ends with one.
  final PracticeSummaryReturnDestination summaryReturnDestination;

  @override
  State<QuestionPracticePage> createState() => _QuestionPracticePageState();
}

class _QuestionPracticePageState extends State<QuestionPracticePage> {
  late final PracticeSessionClock _sessionClock;

  @override
  void initState() {
    super.initState();
    _sessionClock =
        widget.sessionClock ??
        StopwatchPracticeSessionClock(
          initialElapsed:
              widget.launch.resumedAttempt?.elapsedTime ?? Duration.zero,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PracticeBloc(
        launch: widget.launch,
        questionProgressStore: context.read<QuestionProgressStore>(),
        sessionClock: _sessionClock,
      )..add(const PracticeStarted()),
      child: QuestionPracticeView(
        summaryReturnDestination: widget.summaryReturnDestination,
      ),
    );
  }
}
