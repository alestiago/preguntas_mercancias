import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../history/exam_result_settings_view.dart';
import '../../practice/format_elapsed_time.dart';
import '../../practice_summary/practice_summary_page.dart';
import '../cubit/pending_exam_attempt_cubit.dart';
import '../exam_attempt_actions.dart';

/// The simulacro in progress, if any, with "Continuar" and "Descartar"
/// (ADR 0009). Shows nothing when there is none.
class PendingSimulacroSection extends StatelessWidget {
  const PendingSimulacroSection({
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
    return BlocProvider(
      create: (context) => PendingExamAttemptCubit(
        questionProgressStore: context.read<QuestionProgressStore>(),
      ),
      child: BlocBuilder<PendingExamAttemptCubit, ExamAttemptRecord?>(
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
                PendingSimulacroCard(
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
      ),
    );
  }
}

/// A simulacro in progress: what it is, how far it got and its time.
class PendingSimulacroCard extends StatelessWidget {
  const PendingSimulacroCard({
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
    final localizations = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;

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
          Row(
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
                      localizations.pendingSimulacroTitle,
                      style: type.body.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      describeExamResultSettings(
                        localizations,
                        attempt.settings,
                      ),
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w400,
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                    Text(
                      localizations.pendingSimulacroProgress(
                        attempt.answeredCount,
                        attempt.questions.length,
                        formatElapsedTime(attempt.elapsedTime),
                      ),
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w400,
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
          Row(
            children: [
              AppButton(
                key: const ValueKey('pending-simulacro-discard-button'),
                kind: AppButtonKind.quiet,
                onPressed: onDiscard,
                child: Text(localizations.pendingSimulacroDiscard),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: AppButton(
                  key: const ValueKey('pending-simulacro-resume-button'),
                  onPressed: onResume,
                  style: const AppButtonStyle(height: 44),
                  child: Text(localizations.pendingSimulacroResume),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
