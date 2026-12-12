import '../../glossary/cubit/glossary_terms_cubit.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../navigation/app_navigator.dart';
import '../../shared/exam_settings.dart';
import '../../shared/widgets/load_failure_panel.dart';
import '../bloc/practice_bloc.dart';
import '../launch/exam_origin.dart';
import '../session/practice_question_policy.dart';
import '../session/practice_session_configuration.dart';
import '../summary/practice_summary.dart';
import '../summary/practice_summary_page.dart';
import '../widgets/answer_feedback.dart';
import '../widgets/exam_penalty_notice.dart';
import '../widgets/exit_practice_icon_button.dart';
import '../widgets/practice_page_app_bar.dart';
import '../widgets/practice_progress_divider.dart';
import '../widgets/practice_question_header.dart';
import '../widgets/practice_question_panel.dart';
import '../widgets/practice_session_footer.dart';
import '../widgets/question_navigation_drawer.dart';

class PracticeView extends StatefulWidget {
  /// Finds the session footer in tests.
  @visibleForTesting
  static const footerKey = ValueKey('practice-session-footer');

  const PracticeView({
    super.key,
    this.summaryReturnDestination = PracticeSummaryReturnDestination.home,
  });

  final PracticeSummaryReturnDestination summaryReturnDestination;

  @override
  State<PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<PracticeView> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  var _exitApproved = false;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // The app may be closed while in the background: save the simulacro
    // where it is, so it continues there (ADR 0009).
    _lifecycleListener = AppLifecycleListener(
      onHide: () => context.read<PracticeBloc>().saveExamAttempt(),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SummaryListener(
      onSummary: (context, state) => _showSummary(
        context,
        state.summary!,
        examResult: state.examResult,
        examResultSaveFailed: state.examResultSaveFailed,
      ),
      child: BlocBuilder<PracticeBloc, PracticeState>(
        builder: (context, state) {
          final loaded = state is PracticeLoaded && state.questions.isNotEmpty
              ? state
              : null;

          return PopScope(
            canPop:
                _exitApproved || state.exitPolicy == PracticeExitPolicy.allow,
            onPopInvokedWithResult: (didPop, _) async {
              if (!didPop) {
                await _requestExit(context, state);
              }
            },
            child: Scaffold(
              key: _scaffoldKey,
              endDrawerEnableOpenDragGesture:
                  state.isQuestionDrawerNavigationEnabled,
              endDrawer:
                  state is PracticeLoaded &&
                      state.isQuestionDrawerNavigationEnabled
                  ? _QuestionNavigation(state: state)
                  : null,
              appBar: PracticePageAppBar(
                state: state,
                sessionClock: context.read<PracticeBloc>().sessionClock,
                onExitRequested: () => _requestExit(context, state),
                onOpenQuestionNavigator: _openQuestionNavigator,
              ),
              bottomNavigationBar: loaded == null
                  ? null
                  : _PracticeFooter(state: loaded),
              body: SafeArea(
                child: Column(
                  children: [
                    if (loaded != null)
                      PracticeProgressDivider(
                        segments: loaded.progressSegments,
                        currentIndex: loaded.currentIndex,
                        showsResults: loaded.configuration.showsAnswerResults,
                      ),
                    Expanded(
                      child: _PracticeBody(
                        state: state,
                        onOpenQuestionNavigator:
                            state.isQuestionDrawerNavigationEnabled
                            ? _openQuestionNavigator
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _requestExit(BuildContext context, PracticeState state) async {
    switch (state.exitPolicy) {
      case PracticeExitPolicy.blocked:
        return;
      case PracticeExitPolicy.confirm:
        final choice = await showExitExamDialog(context);
        if (choice == null || !context.mounted) {
          return;
        }
        final bloc = context.read<PracticeBloc>();
        switch (choice) {
          case ExamExitChoice.pause:
            await bloc.saveExamAttempt();
          case ExamExitChoice.discard:
            await bloc.discardExamAttempt();
        }
        if (!context.mounted) {
          return;
        }
        setState(() => _exitApproved = true);
        await WidgetsBinding.instance.endOfFrame;
        if (context.mounted) {
          AppNavigator.pop(context);
        }
        return;
      case PracticeExitPolicy.allow:
        AppNavigator.pop(context);
        return;
    }
  }

  void _showSummary(
    BuildContext context,
    PracticeSummary summary, {
    required ExamResultRecord? examResult,
    required bool examResultSaveFailed,
  }) {
    // The messenger outlives this route, so the message shows on the summary.
    final messenger = ScaffoldMessenger.of(context);
    final saveFailureMessage = AppLocalizations.of(context)
        .examResultSaveFailure;
    final session = context.read<PracticeBloc>().configuration;
    AppNavigator.replace<void, void>(
      context,
      PracticeSummaryPage(
        summary: summary,
        returnDestination: widget.summaryReturnDestination,
        exam: session.exam,
        origin: session.origin ?? const ExamOrigin.officialExam(),
        result: examResult,
      ),
    );
    if (examResultSaveFailed) {
      messenger.showSnackBar(SnackBar(content: Text(saveFailureMessage)));
    }
  }

  void _openQuestionNavigator() {
    _scaffoldKey.currentState?.openEndDrawer();
  }
}

/// Calls [onSummary] once, when the session ends and its summary appears.
class _SummaryListener extends BlocListener<PracticeBloc, PracticeState> {
  _SummaryListener({
    required void Function(BuildContext context, PracticeLoaded state)
    onSummary,
    super.child,
  }) : super(
         listenWhen: (previous, current) =>
             _summaryOf(previous) == null && _summaryOf(current) != null,
         // Only a loaded state has a summary, so listenWhen let a loaded one
         // through.
         listener: (context, state) =>
             onSummary(context, state as PracticeLoaded),
       );

  static PracticeSummary? _summaryOf(PracticeState state) {
    return state is PracticeLoaded ? state.summary : null;
  }
}

/// The drawer that jumps to any question of the session, and closes when one
/// is chosen.
class _QuestionNavigation extends StatelessWidget {
  const _QuestionNavigation({required this.state});

  final PracticeLoaded state;

  @override
  Widget build(BuildContext context) {
    return QuestionNavigationDrawer(
      state: state,
      onQuestionSelected: (index) {
        Navigator.of(context).pop();
        context.read<PracticeBloc>().add(QuestionNavigationPressed(index));
      },
    );
  }
}

/// The footer of a session with questions: the main action, going back a
/// question, and the verdict of the answer.
class _PracticeFooter extends StatelessWidget {
  const _PracticeFooter({required this.state});

  final PracticeLoaded state;

  @override
  Widget build(BuildContext context) {
    return _PracticeSessionFooterBar(
      child: PracticeSessionFooter(
        primaryAction: state.primaryAction,
        isPrimaryActionEnabled: state.isPrimaryActionEnabled,
        isPreviousActionEnabled: state.isPreviousActionEnabled,
        onPrimaryAction: () => _performPrimaryAction(context),
        onPreviousQuestion: () =>
            context.read<PracticeBloc>().add(const PreviousQuestionPressed()),
        banner: _answerVerdictBannerFor(state),
      ),
    );
  }

  void _performPrimaryAction(BuildContext context) {
    switch (state.primaryAction) {
      case PracticePrimaryAction.finish:
        switch (state.configuration.completionDestination) {
          case PracticeCompletionDestination.summary:
            context.read<PracticeBloc>().add(const PracticeFinishRequested());
          case PracticeCompletionDestination.previousRoute:
            AppNavigator.pop(context);
          case null:
            throw StateError('A finishing session needs a destination.');
        }
        return;
      case PracticePrimaryAction.next || PracticePrimaryAction.restart:
        context.read<PracticeBloc>().add(const NextQuestionPressed());
        return;
    }
  }
}

class _PracticeBody extends StatelessWidget {
  const _PracticeBody({
    required this.state,
    required this.onOpenQuestionNavigator,
  });

  final PracticeState state;
  final VoidCallback? onOpenQuestionNavigator;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      PracticeLoading() => const AppLoadingIndicator(),
      PracticeLoadFailure() => LoadFailurePanel(
        message: Text(AppLocalizations.of(context).practiceLoadFailure),
        onRetry: () => context.read<PracticeBloc>().add(const RetryPressed()),
      ),
      PracticeLoaded(
        questions: final questions,
        pendingBatchState: PendingBatchLoading(),
      )
          when questions.isEmpty =>
        const AppLoadingIndicator(),
      PracticeLoaded(
        questions: final questions,
        pendingBatchState: PendingBatchFailure(),
      )
          when questions.isEmpty =>
        LoadFailurePanel(
          message: Text(AppLocalizations.of(context).practiceLoadFailure),
          onRetry: () =>
              context.read<PracticeBloc>().add(const PendingBatchRetried()),
        ),
      PracticeLoaded(questions: final questions) when questions.isEmpty =>
        const _EmptyState(),
      PracticeLoaded loadedState => _PracticeContent(
        state: loadedState,
        onOpenQuestionNavigator: onOpenQuestionNavigator,
      ),
    };
  }
}

class _PracticeContent extends StatelessWidget {
  const _PracticeContent({
    required this.state,
    required this.onOpenQuestionNavigator,
  });

  final PracticeLoaded state;
  final VoidCallback? onOpenQuestionNavigator;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _PracticeContentLayout(
            state: state,
            question: question,
            onAnswer: (option) =>
                context.read<PracticeBloc>().add(AnswerPressed(option)),
            onOpenQuestionNavigator: onOpenQuestionNavigator,
          ),
        ),
      ],
    );
  }
}

class _PracticeContentLayout extends StatelessWidget {
  const _PracticeContentLayout({
    required this.state,
    required this.question,
    required this.onAnswer,
    required this.onOpenQuestionNavigator,
  });

  final PracticeLoaded state;
  final Question question;
  final ValueChanged<QuestionOption> onAnswer;
  final VoidCallback? onOpenQuestionNavigator;

  @override
  Widget build(BuildContext context) {
    return AppContentFrame(
      style: const AppContentFrameStyle(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space16,
          AppLayout.pageHorizontalInset,
          AppSpacing.space24,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PracticeQuestionHeader(
            question: question,
            currentQuestionNumber: state.displayQuestionNumber,
            questionCount: state.displayQuestionCount,
            onOpenQuestionNavigator: onOpenQuestionNavigator,
          ),
          const SizedBox(height: AppSpacing.space8),
          PracticeQuestionPanel(
            question: question,
            answerPresentation: state.currentAnswerPresentation,
            selectedOption: state.selectedOption,
            onAnswer: onAnswer,
            showsResult: state.configuration.showsAnswerResults,
            // Loaded with the catalog, usually before any practice opens.
            glossary: state.configuration.showsTermDefinitions
                ? context.watch<GlossaryTermsCubit>().state
                : Glossary.empty,
          ),
          if (question.reference case final reference?
              when state.showsCurrentAnswerResult) ...[
            const SizedBox(height: 16),
            AnswerReferenceNote(reference: reference),
          ],
          if (state.pendingBatchState case PendingBatchLoading()) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(
              key: ValueKey('pending-batch-loading'),
            ),
          ],
          if (state.pendingBatchState case PendingBatchFailure()) ...[
            const SizedBox(height: 16),
            _PendingBatchFailurePanel(
              onRetry: () =>
                  context.read<PracticeBloc>().add(const PendingBatchRetried()),
            ),
          ],
        ],
      ),
    );
  }
}

class _PracticeSessionFooterBar extends StatelessWidget {
  const _PracticeSessionFooterBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;

    return DecoratedBox(
      key: PracticeView.footerKey,
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(top: BorderSide(color: colors.outline)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space12,
          AppLayout.pageHorizontalInset,
          AppSpacing.space20,
        ),
        child: AppContentFrame(heightFactor: 1, child: child),
      ),
    );
  }
}

class _PendingBatchFailurePanel extends StatelessWidget {
  const _PendingBatchFailurePanel({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return AppBanner(
      key: const ValueKey('pending-batch-failure'),
      icon: const Icon(Icons.error_outline),
      style: AppBannerStyle(
        backgroundColor: colors.incorrectContainer,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12,
          vertical: AppSpacing.space4,
        ),
        iconColor: colors.onIncorrectContainer,
        textStyle: TextStyle(color: colors.onIncorrectContainer),
      ),
      action: AppButton(
        key: const ValueKey('pending-batch-retry-button'),
        kind: AppButtonKind.quiet,
        onPressed: onRetry,
        child: Text(l10n.retry),
      ),
      child: Text(l10n.practiceLoadFailure),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return AppMessagePanel(
      icon: const Icon(Icons.quiz_outlined),
      message: Text(AppLocalizations.of(context).noQuestionsAvailable),
    );
  }
}

/// The verdict for the footer, once the current question is answered in a
/// session that shows results. A simulacro that keeps its results for the
/// end and penalizes reminds what an answer may take away instead.
Widget? _answerVerdictBannerFor(PracticeLoaded state) {
  final configuration = state.configuration;
  final scoring = configuration.scoring;
  if (configuration.exam != null &&
      !configuration.showsAnswerResults &&
      ExamPenaltyNotice.penalizes(scoring)) {
    return ExamPenaltyNotice(
      key: const ValueKey('exam-penalty-notice'),
      scoring: scoring,
    );
  }
  final selectedOption = state.selectedOption;
  if (selectedOption == null || !state.showsCurrentAnswerResult) {
    return null;
  }
  final question = state.currentQuestion;
  final isCorrect = question.isCorrect(selectedOption);

  return AnswerVerdictBanner(
    key: ValueKey(question.code),
    question: question,
    answerPresentation: state.currentAnswerPresentation,
    selectedOption: selectedOption,
    points: scoresInPoints(scoring)
        ? scoring.points(
            correctCount: isCorrect ? 1 : 0,
            incorrectCount: isCorrect ? 0 : 1,
            unansweredCount: 0,
          )
        : null,
  );
}

extension _PracticeLoadedPresentation on PracticeLoaded {
  int get displayQuestionNumber => currentIndex + 1;

  bool get showsCurrentAnswerResult =>
      answered && configuration.showsAnswerResults;

  int get displayQuestionCount {
    final pendingOptions = configuration.pendingOptions;
    if (pendingOptions == null) {
      return questions.length;
    }

    final section = this.section;
    if (section != null) {
      return pendingOptions.initialQuestionCountsBySection[section] ??
          questions.length;
    }

    return pendingOptions.initialQuestionCount ?? questions.length;
  }

  List<SessionQuestionStatus> get progressSegments {
    return [for (final question in questions) sessionStatusFor(question)];
  }
}
