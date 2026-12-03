import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_configuration.dart';
import '../../app/widgets/load_failure_panel.dart';
import '../../exam_attempts/widgets/pending_simulacro_card.dart';
import '../../history/history_page.dart';
import '../../navigation/app_navigator.dart';
import '../../practice/practice_launch.dart';
import '../../practice/practice_page.dart';
import '../../practice/practice_session_config.dart';
import '../../search/question_search_page.dart';
import '../../settings/bloc/settings_bloc.dart';
import '../../simulacro_setup/simulacro_setup_page.dart';
import '../../settings/settings_page.dart';
import '../bloc/home_bloc.dart';
import '../widgets/home_progress_summary.dart';

class QuestionHomeView extends StatelessWidget {
  const QuestionHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final localizations = AppLocalizations.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(context.read<QuizAppConfiguration>().title),
            actions: [
              if (state case AsyncData(value: final home))
                IconButton(
                  key: const ValueKey('question-search-button'),
                  tooltip: localizations.questionSearchTitle,
                  onPressed: () => _openSearch(context, home),
                  icon: const Icon(Icons.search),
                ),
              if (state case AsyncData(value: final home))
                IconButton(
                  key: const ValueKey('answer-history-button'),
                  tooltip: localizations.answerHistoryTitle,
                  onPressed: () => _openAnswerHistory(context, home),
                  icon: const Icon(Icons.history),
                ),
              if (state is AsyncData<HomeData>)
                IconButton(
                  key: const ValueKey('settings-button'),
                  tooltip: localizations.settingsTitle,
                  onPressed: () => _openSettings(context),
                  icon: const Icon(Icons.settings),
                ),
            ],
          ),
          body: SafeArea(
            child: switch (state) {
              AsyncLoading() => const AppLoadingIndicator(),
              AsyncFailure() => LoadFailurePanel(
                message: Text(localizations.homeLoadFailure),
                onRetry: () {
                  context.read<HomeBloc>().add(const HomeRetried());
                },
              ),
              AsyncData(value: final home) => _HomeContent(
                state: home,
                onStartSimulacroPractice: () =>
                    _openSimulacroPractice(context, home),
                onStartReviewPractice: () => _openReviewPractice(context, home),
                onStartPendingPractice: () =>
                    _openPendingPractice(context, home),
              ),
            },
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
    AppNavigator.push<void>(context, QuestionPracticePage(launch: launch));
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
    AppNavigator.push<void>(
      context,
      SimulacroSetupPage(catalog: state.catalog),
    );
  }

  void _openReviewPractice(BuildContext context, HomeData state) {
    _openPractice(
      context,
      practiceLaunchFactory.review(
        catalog: state.catalog,
        shuffleAnswers: _shuffleAnswers(context),
      ),
    );
  }

  void _openPendingPractice(BuildContext context, HomeData state) {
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
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context);

    return AppContentFrame(
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppLayout.pageHorizontalInset,
          24,
          AppLayout.pageHorizontalInset,
          28,
        ),
        children: [
          PendingSimulacroSection(
            catalog: state.catalog,
            padding: const EdgeInsets.only(bottom: 24),
          ),
          Text(
            localizations.homeProgressTitle,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: AppTypography.strongWeight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            localizations.questionsInBank(state.totalQuestionCount),
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 28),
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
