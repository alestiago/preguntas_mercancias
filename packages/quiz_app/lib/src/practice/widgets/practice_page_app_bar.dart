import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_configuration.dart';
import '../../shared/exam_points_format.dart';
import '../../shared/exam_settings.dart';
import '../../shared/format_elapsed_time.dart';
import '../bloc/practice_bloc.dart';
import '../session/practice_session_clock.dart';
import '../session/practice_session_configuration.dart';
import 'exit_practice_icon_button.dart';

class PracticePageAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  /// Finds the button that opens the question list in tests.
  static const navigatorButtonKey = ValueKey(
    'question-navigation-app-bar-button',
  );

  /// Finds the title naming the section in tests.
  @visibleForTesting
  static const sectionTitleKey = ValueKey('practice-section-title');

  /// Finds the simulacro timer in tests.
  @visibleForTesting
  static const elapsedTimeKey = ValueKey('simulacro-elapsed-time');

  /// Finds the score in tests.
  @visibleForTesting
  static const scorePillKey = ValueKey('score-pill');

  const PracticePageAppBar({
    super.key,
    required this.state,
    required this.sessionClock,
    required this.onExitRequested,
    required this.onOpenQuestionNavigator,
  });

  final PracticeState state;
  final PracticeSessionClock sessionClock;
  final VoidCallback onExitRequested;
  final VoidCallback onOpenQuestionNavigator;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final l10n = AppLocalizations.of(context);

    return AppTopBar(
      leading: state is PracticeLoaded && state.configuration.showsExitAction
          ? ExitPracticeIconButton(onPressed: onExitRequested)
          : null,
      title: state.configuration.showsElapsedTime
          ? _ExamModeTitle(
              title: state.title(context),
              sessionClock: sessionClock,
            )
          : switch (state.sectionLabel(context)) {
              final sectionLabel? => _SectionTitle(
                section: sectionLabel,
                mode: state.title(context),
              ),
              null => Text(
                state.title(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            },
      actions: [
        // The score would give away the results that the exam keeps for the
        // summary.
        if (state.configuration.showsAnswerResults)
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: state.isQuestionDrawerNavigationEnabled ? 4 : 16,
            ),
            child: _ScorePill(
              correctAttemptCount: state.correctAttemptCount,
              totalAttemptCount: state.totalAttemptCount,
              scoring: state.configuration.scoring,
            ),
          ),
        if (state.isQuestionDrawerNavigationEnabled)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IconButton(
              key: PracticePageAppBar.navigatorButtonKey,
              tooltip: l10n.questionNavigationOpen,
              onPressed: onOpenQuestionNavigator,
              icon: const Icon(Icons.grid_view),
            ),
          ),
      ],
    );
  }
}

/// The section of a session that practices only one, over the kind of
/// practice. With large text only the section fits in the bar.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.section, required this.mode});

  final String section;
  final String mode;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final sectionText = Text(
      section,
      key: PracticePageAppBar.sectionTitleKey,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (context.prefersLargeText) {
      return Semantics(
        label: '$mode, $section',
        child: ExcludeSemantics(child: sectionText),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionText,
        Text(
          mode,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.typography.label.copyWith(
            fontWeight: FontWeight.w400,
            color: theme.colors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class _ExamModeTitle extends StatelessWidget {
  const _ExamModeTitle({required this.title, required this.sessionClock});

  final String title;
  final PracticeSessionClock sessionClock;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: AppSpacing.space8),
        _ExamElapsedTimer(sessionClock: sessionClock),
      ],
    );
  }
}

class _ExamElapsedTimer extends StatefulWidget {
  const _ExamElapsedTimer({required this.sessionClock});

  final PracticeSessionClock sessionClock;

  @override
  State<_ExamElapsedTimer> createState() => _ExamElapsedTimerState();
}

class _ExamElapsedTimerState extends State<_ExamElapsedTimer> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final elapsedTime = formatElapsedTime(widget.sessionClock.elapsed);

    return Semantics(
      label: AppLocalizations.of(context).elapsedTimeSemantics(elapsedTime),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.surfaceMuted,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            key: PracticePageAppBar.elapsedTimeKey,
            elapsedTime,
            maxLines: 1,
            style: theme.typography.label.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colors.onSurfaceMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({
    required this.correctAttemptCount,
    required this.totalAttemptCount,
    required this.scoring,
  });

  final int correctAttemptCount;
  final int totalAttemptCount;

  /// How the answers score. When it isn't one point per correct answer, the
  /// pill shows the points so far instead of the correct answers.
  final ExamScoring scoring;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (scoresInPoints(scoring)) {
      final points = ExamPointsFormat.total(
        l10n,
        scoring.points(
          correctCount: correctAttemptCount,
          incorrectCount: totalAttemptCount - correctAttemptCount,
          unansweredCount: 0,
        ),
      );
      return Semantics(
        label: l10n.scorePointsSemantics(points, totalAttemptCount),
        excludeSemantics: true,
        child: AppPill(
          key: PracticePageAppBar.scorePillKey,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline),
              const SizedBox(width: 4),
              Flexible(child: Text(l10n.scorePillPoints(points))),
            ],
          ),
        ),
      );
    }
    final scorePercentage = totalAttemptCount == 0
        ? 0
        : ((correctAttemptCount / totalAttemptCount) * 100).round();
    final useCompactLabel =
        MediaQuery.sizeOf(context).width < 400 || context.prefersLargeText;
    final visibleLabel = useCompactLabel
        ? l10n.scorePillCompact(correctAttemptCount, totalAttemptCount)
        : l10n.scorePill(
            correctAttemptCount,
            totalAttemptCount,
            scorePercentage,
          );

    return Semantics(
      label: l10n.scoreSemantics(
        correctAttemptCount,
        totalAttemptCount,
        scorePercentage,
      ),
      excludeSemantics: true,
      // The icon says that the numbers are correct answers, not progress.
      child: AppPill(
        key: PracticePageAppBar.scorePillKey,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline),
            const SizedBox(width: 4),
            Flexible(child: Text(visibleLabel)),
          ],
        ),
      ),
    );
  }
}

extension _PracticeStateTitle on PracticeState {
  /// What the user calls the session's only section, or null when it
  /// practices every section.
  String? sectionLabel(BuildContext context) {
    final code = section;
    if (code == null) {
      return null;
    }
    final sections = context.read<QuizAppConfiguration>().questionBank.sections;
    return sections
            .where((section) => section.code == code)
            .firstOrNull
            ?.label ??
        code;
  }

  String title(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (mode) {
      PracticeMode.pending => l10n.pendingQuestions,
      PracticeMode.review => l10n.reviewPracticeTitle,
      PracticeMode.mistakeReview => l10n.mistakeReviewTitle,
      PracticeMode.exam => l10n.startSimulacro,
      PracticeMode.standard || PracticeMode.singleQuestion =>
        context.read<QuizAppConfiguration>().title(context),
    };
  }
}
