import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../../l10n/app_localizations.dart';
import 'answer_history_view.dart';
import 'exam_history_view.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key, required this.catalog});

  final QuestionCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    // Simulacros come first: they are the higher-level view, and the one
    // users asked for (plans/EXAM_HISTORY_PLAN.md).
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(localizations.answerHistoryTitle),
          bottom: TabBar(
            tabs: [
              Tab(
                key: const ValueKey('history-exams-tab'),
                text: localizations.historyExamsTab,
              ),
              Tab(
                key: const ValueKey('history-answers-tab'),
                text: localizations.historyAnswersTab,
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              ExamHistoryView(catalog: catalog),
              const AnswerHistoryView(),
            ],
          ),
        ),
      ),
    );
  }
}
