import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../practice/summary/practice_summary_page.dart';
import '../../shared/exam_settings.dart';
import '../../shared/format_elapsed_time.dart';
import '../cubit/pending_exam_attempt_cubit.dart';
import '../exam_attempt_actions.dart';

/// The simulacro in progress, if any, with "Continuar" and "Descartar"
/// (ADR 0009). Shows nothing when there is none.
class PendingExamAttemptSection extends StatelessWidget {
  const PendingExamAttemptSection({
    super.key,
    required this.catalog,
    this.title,
    this.padding = EdgeInsets.zero,
    this.replacesRoute = false,
    this.summaryReturnDestination = PracticeSummaryReturnDestination.home,
  });

  final QuestionCatalog catalog;

  /// Shown above the card, such as "En curso".
  final Widget? title;

  /// Around the section, when it shows.
  final EdgeInsetsGeometry padding;

  /// Whether continuing replaces the current page instead of pushing.
  final bool replacesRoute;

  /// Where the summary of the simulacro goes back to.
  final PracticeSummaryReturnDestination summaryReturnDestination;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PendingExamAttemptCubit, ExamAttemptRecord?>(
      builder: (context, attempt) {
        if (attempt == null) {
          return const SizedBox.shrink();
        }
        final title = this.title;
        return Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 4,
                    bottom: 8,
                  ),
                  child: Semantics(
                    header: true,
                    child: DefaultTextStyle.merge(
                      style: UiKitTheme.of(context).typography.label.copyWith(
                        color: UiKitTheme.of(context).colors.onSurfaceMuted,
                      ),
                      child: title,
                    ),
                  ),
                ),
              PendingExamAttemptCard(
                attempt: attempt,
                onResume: () => resumeExamAttempt(
                  context,
                  catalog: catalog,
                  attempt: attempt,
                  replace: replacesRoute,
                  summaryReturnDestination: summaryReturnDestination,
                ),
                onDiscard: () => confirmDiscardExamAttempt(context, attempt),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A simulacro in progress: what it is, how far it got and its time.
class PendingExamAttemptCard extends StatelessWidget {
  /// Finds the button that confirms discarding the simulacro in progress in tests.
  static const confirmDiscardButtonKey = ValueKey(
    'confirm-discard-pending-simulacro-button',
  );

  /// Finds the button that confirms replacing the simulacro in progress in tests.
  static const confirmReplaceButtonKey = ValueKey(
    'confirm-replace-pending-simulacro-button',
  );

  /// Finds the button that discards the simulacro in progress in tests.
  static const discardButtonKey = ValueKey('pending-simulacro-discard-button');

  /// Finds the button that continues the simulacro in progress in tests.
  static const resumeButtonKey = ValueKey('pending-simulacro-resume-button');

  const PendingExamAttemptCard({
    super.key,
    required this.attempt,
    required this.onResume,
    required this.onDiscard,
  });

  final ExamAttemptRecord attempt;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;

    return AppSurface(
      key: const ValueKey('pending-simulacro-card'),
      style: AppSurfaceStyle(
        color: colors.accentContainer,
        side: BorderSide.none,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(attempt: attempt),
          const SizedBox(height: AppSpacing.space12),
          AppProgressBar(
            total: attempt.questions.length,
            segments: [
              AppProgressSegment(
                value: attempt.answeredCount,
                color: colors.accent,
              ),
            ],
            style: AppProgressBarStyle(height: 4, trackColor: colors.surface),
          ),
          const SizedBox(height: AppSpacing.space12),
          _Actions(onDiscard: onDiscard, onResume: onResume),
        ],
      ),
    );
  }
}

/// A pause badge, then what the simulacro is and how far it got.
class _Heading extends StatelessWidget {
  const _Heading({required this.attempt});

  final ExamAttemptRecord attempt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;
    final detailStyle = type.label.copyWith(
      fontWeight: FontWeight.w400,
      color: colors.onSurfaceMuted,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppStatusBadge(
          style: AppStatusBadgeStyle(
            color: colors.accent,
            backgroundColor: colors.surface,
          ),
          child: const Icon(Icons.pause),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.space2,
            children: [
              Text(
                l10n.pendingSimulacroTitle,
                style: type.body.copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              Text(
                describeExamResultSettings(l10n, attempt.settings),
                style: detailStyle,
              ),
              Text(
                l10n.pendingSimulacroProgress(
                  attempt.answeredCount,
                  attempt.questions.length,
                  formatElapsedTime(attempt.elapsedTime),
                ),
                style: detailStyle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Descartar", quiet, and "Continuar", which takes the rest of the row.
class _Actions extends StatelessWidget {
  const _Actions({required this.onDiscard, required this.onResume});

  final VoidCallback onDiscard;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        AppButton(
          key: PendingExamAttemptCard.discardButtonKey,
          kind: AppButtonKind.quiet,
          onPressed: onDiscard,
          child: Text(l10n.pendingSimulacroDiscard),
        ),
        const SizedBox(width: AppSpacing.space8),
        Expanded(
          child: AppButton(
            key: PendingExamAttemptCard.resumeButtonKey,
            onPressed: onResume,
            style: const AppButtonStyle(height: 44),
            child: Text(l10n.pendingSimulacroResume),
          ),
        ),
      ],
    );
  }
}
