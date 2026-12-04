import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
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
        appBar: AppTopBar(title: Text(localizations.answerHistoryTitle)),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppContentFrame(
                style: const AppContentFrameStyle(
                  padding: EdgeInsets.fromLTRB(
                    AppLayout.pageHorizontalInset,
                    AppSpacing.space4,
                    AppLayout.pageHorizontalInset,
                    AppSpacing.space8,
                  ),
                ),
                child: Builder(
                  builder: (context) {
                    final controller = DefaultTabController.of(context);
                    return ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) => AppSegmentedControl(
                        selectedIndex: controller.index,
                        onChanged: controller.animateTo,
                        segments: [
                          Text(
                            localizations.historyExamsTab,
                            key: const ValueKey('history-exams-tab'),
                          ),
                          Text(
                            localizations.historyAnswersTab,
                            key: const ValueKey('history-answers-tab'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ExamHistoryView(catalog: catalog),
                    AnswerHistoryView(catalog: catalog),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
