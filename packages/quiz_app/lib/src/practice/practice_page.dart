import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;

import 'bloc/practice_bloc.dart';
import 'launch/practice_launch.dart';
import 'session/practice_session_clock.dart';
import 'summary/practice_summary_page.dart';
import 'view/practice_view.dart';
import '../navigation/app_page.dart';

class PracticePage extends StatefulWidget implements AppPage {
  const PracticePage({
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
  AnalyticsScreen get screen => AnalyticsScreen.practice;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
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
      child: PracticeView(
        summaryReturnDestination: widget.summaryReturnDestination,
      ),
    );
  }
}
