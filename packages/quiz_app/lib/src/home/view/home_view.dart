import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_configuration.dart';
import '../../exam_attempts/widgets/pending_exam_attempt_card.dart';
import '../../history/history_page.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/launch/practice_launch.dart';
import '../../practice/practice_page.dart';
import '../../practice/session/practice_session_configuration.dart';
import '../../search/question_search_page.dart';
import '../../section_selection/section_selection_page.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../../settings/settings_page.dart';
import '../../shared/widgets/async_state_view.dart';
import '../../exam_setup/exam_setup_page.dart';
import '../bloc/home_bloc.dart';
import '../widgets/home_progress_summary.dart';

class HomeView extends StatelessWidget {
  /// Finds the button that opens the search in tests.
  static const searchButtonKey = ValueKey('question-search-button');

  /// Finds the button that opens the history in tests.
  static const historyButtonKey = ValueKey('answer-history-button');

  /// Finds the button that opens the settings in tests.
  static const settingsButtonKey = ValueKey('settings-button');

  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);

        return Scaffold(
          appBar: AppTopBar(
            title: Text(context.read<QuizAppConfiguration>().title(context)),
            actions: [
              if (state case AsyncData(value: final home))
                IconButton(
                  key: HomeView.searchButtonKey,
                  tooltip: l10n.questionSearchTitle,
                  onPressed: () => _openSearch(context, home),
                  icon: const Icon(Icons.search),
                ),
              if (state case AsyncData(value: final home))
                IconButton(
                  key: HomeView.historyButtonKey,
                  tooltip: l10n.answerHistoryTitle,
                  onPressed: () => _openAnswerHistory(context, home),
                  icon: const Icon(Icons.history),
                ),
              if (state is AsyncData<HomeData>)
                IconButton(
                  key: HomeView.settingsButtonKey,
                  tooltip: l10n.settingsTitle,
                  onPressed: () => _openSettings(context),
                  icon: const Icon(Icons.settings),
                ),
            ],
          ),
          body: SafeArea(
            child: AsyncStateView(
              state: state,
              failureMessage: Text(l10n.homeLoadFailure),
              onRetry: () => context.read<HomeBloc>().add(const HomeRetried()),
              builder: (context, home) => _HomeContent(
                state: home,
                onStartSimulacroPractice: () =>
                    _openSimulacroPractice(context, home),
                onStartReviewPractice: () => _openReviewPractice(context, home),
                onStartPendingPractice: () =>
                    _openPendingPractice(context, home),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Whether a session started now shuffles its answers.
  bool _shuffleAnswers(BuildContext context) {
    return context.read<SettingsBloc>().state.answerShuffleEnabled;
  }

  void _openSettings(BuildContext context) {
    AppNavigator.push<void>(context, const SettingsPage());
  }

  void _openPractice(BuildContext context, PracticeLaunch launch) {
    AppNavigator.push<void>(context, PracticePage(launch: launch));
  }

  void _openSearch(BuildContext context, HomeData state) {
    AppNavigator.push<void>(
      context,
      QuestionSearchPage(catalog: state.catalog),
    );
  }

  void _openAnswerHistory(BuildContext context, HomeData state) {
    AppNavigator.push<void>(context, HistoryPage(catalog: state.catalog));
  }

  void _openSimulacroPractice(BuildContext context, HomeData state) {
    AppNavigator.push<void>(context, ExamSetupPage(catalog: state.catalog));
  }

  /// Whether the user chooses a section before practicing, as when the bank
  /// has more than one.
  bool _choosesSection(BuildContext context) {
    return context.read<QuizAppConfiguration>().questionBank.sections.length >
        1;
  }

  void _openSectionSelection(
    BuildContext context,
    HomeData state,
    PracticeMode mode,
  ) {
    AppNavigator.push<void>(
      context,
      SectionSelectionPage(catalog: state.catalog, mode: mode),
    );
  }

  void _openReviewPractice(BuildContext context, HomeData state) {
    if (_choosesSection(context)) {
      _openSectionSelection(context, state, PracticeMode.review);
      return;
    }
    _openPractice(
      context,
      practiceLaunchFactory.review(
        catalog: state.catalog,
        shuffleAnswers: _shuffleAnswers(context),
      ),
    );
  }

  void _openPendingPractice(BuildContext context, HomeData state) {
    if (_choosesSection(context)) {
      _openSectionSelection(context, state, PracticeMode.pending);
      return;
    }
    _openPractice(
      context,
      practiceLaunchFactory.pending(
        catalog: state.catalog,
        shuffleAnswers: _shuffleAnswers(context),
        options: PendingPracticeOptions(
          initialQuestionCount: state.unansweredQuestionCount,
          initialQuestionCountsBySection: state.pendingQuestionCountsBySection,
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.state,
    required this.onStartSimulacroPractice,
    required this.onStartReviewPractice,
    required this.onStartPendingPractice,
  });

  final HomeData state;
  final VoidCallback onStartSimulacroPractice;
  final VoidCallback onStartReviewPractice;
  final VoidCallback onStartPendingPractice;

  @override
  Widget build(BuildContext context) {
    return AppContentFrame(
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space16,
          AppLayout.pageHorizontalInset,
          AppSpacing.space28,
        ),
        children: [
          PendingExamAttemptSection(
            catalog: state.catalog,
            padding: const EdgeInsets.only(bottom: AppSpacing.space28),
          ),
          HomeProgressSummary(
            state: state,
            examQuestionCount: context
                .read<QuizAppConfiguration>()
                .mainExam
                .questionCount,
            onStartSimulacroPractice: onStartSimulacroPractice,
            onStartReviewPractice: onStartReviewPractice,
            onStartPendingPractice: onStartPendingPractice,
          ),
        ],
      ),
    );
  }
}
