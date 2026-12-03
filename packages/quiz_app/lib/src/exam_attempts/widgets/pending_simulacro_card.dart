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
                        style: Theme.of(context).textTheme.titleSmall,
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
    final theme = Theme.of(context);

    return AppSurface(
      key: const ValueKey('pending-simulacro-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.pause_circle_outline,
                color: theme.colorScheme.primary,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      localizations.pendingSimulacroTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: AppTypography.strongWeight,
                      ),
                    ),
                    Text(
                      describeExamResultSettings(
                        localizations,
                        attempt.settings,
                      ),
                    ),
                    Text(
                      localizations.pendingSimulacroProgress(
                        attempt.answeredCount,
                        attempt.questions.length,
                        formatElapsedTime(attempt.elapsedTime),
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                key: const ValueKey('pending-simulacro-discard-button'),
                onPressed: onDiscard,
                child: Text(localizations.pendingSimulacroDiscard),
              ),
              FilledButton(
                key: const ValueKey('pending-simulacro-resume-button'),
                onPressed: onResume,
                child: Text(localizations.pendingSimulacroResume),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
