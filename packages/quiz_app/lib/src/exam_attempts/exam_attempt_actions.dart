import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../history/exam_result_settings_view.dart';
import '../navigation/app_navigator.dart';
import '../practice/practice_launch.dart';
import '../practice/practice_page.dart';
import '../practice_summary/practice_summary_page.dart';
import '../settings/bloc/settings_bloc.dart';

// What any screen can do with the simulacro in progress (ADR 0009).

/// Opens the paused [attempt] where it was left. With [replace], it takes the
/// place of the current page, so its summary goes back where that page would.
///
/// An attempt whose questions all left the bank is discarded, with a
/// message.
Future<void> resumeExamAttempt(
  BuildContext context, {
  required QuestionCatalog catalog,
  required ExamAttemptRecord attempt,
  bool replace = false,
  PracticeSummaryReturnDestination summaryReturnDestination =
      PracticeSummaryReturnDestination.home,
}) async {
  final launch = practiceLaunchFactory.resumedSimulacro(
    attempt: attempt,
    exam: examFollowing(
      context.read<QuizAppConfiguration>(),
      examId: attempt.examId,
      settings: attempt.settings,
    ),
    catalog: catalog,
    shuffleAnswers: context.read<SettingsBloc>().state.answerShuffleEnabled,
  );
  if (launch == null) {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).pendingSimulacroUnavailable;
    await _discard(context, attempt);
    messenger.showSnackBar(SnackBar(content: Text(message)));
    return;
  }
  final page = QuestionPracticePage(
    launch: launch,
    summaryReturnDestination: summaryReturnDestination,
  );
  if (replace) {
    await AppNavigator.replace<void, void>(context, page);
  } else {
    await AppNavigator.push<void>(context, page);
  }
}

/// Asks to discard [attempt], and discards it. Completes with whether it was
/// discarded.
Future<bool> confirmDiscardExamAttempt(
  BuildContext context,
  ExamAttemptRecord attempt,
) async {
  final localizations = AppLocalizations.of(context);
  final confirmed = await AppConfirmDialog.show(
    context,
    title: Text(localizations.pendingSimulacroDiscardConfirmationTitle),
    content: Text(localizations.pendingSimulacroDiscardConfirmationMessage),
    cancelLabel: Text(localizations.cancel),
    confirmLabel: Text(
      localizations.pendingSimulacroDiscard,
      key: const ValueKey('confirm-discard-pending-simulacro-button'),
    ),
  );
  if (!confirmed || !context.mounted) {
    return false;
  }
  await _discard(context, attempt);
  return true;
}

/// Before a new simulacro starts: when one is in progress, asks to discard
/// it, since a bank has one at most. Completes with whether the new one may
/// start.
Future<bool> confirmReplacingExamAttempt(BuildContext context) async {
  final store = context.read<QuestionProgressStore>();
  final ExamAttemptRecord? attempt;
  try {
    attempt = await store.loadExamAttempt();
  } catch (_) {
    // Unreadable: nothing can be shown to discard, and the new simulacro
    // replaces it when it is saved.
    return true;
  }
  if (attempt == null) {
    return true;
  }
  if (!context.mounted) {
    return false;
  }
  final localizations = AppLocalizations.of(context);
  final confirmed = await AppConfirmDialog.show(
    context,
    title: Text(localizations.pendingSimulacroDiscardConfirmationTitle),
    content: Text(
      localizations.pendingSimulacroReplaceConfirmationMessage(
        attempt.answeredCount,
        attempt.questions.length,
      ),
    ),
    cancelLabel: Text(localizations.cancel),
    confirmLabel: Text(
      localizations.pendingSimulacroReplaceConfirm,
      key: const ValueKey('confirm-replace-pending-simulacro-button'),
    ),
  );
  if (!confirmed || !context.mounted) {
    return false;
  }
  await _discard(context, attempt);
  return true;
}

Future<void> _discard(BuildContext context, ExamAttemptRecord attempt) async {
  try {
    await context.read<QuestionProgressStore>().discardExamAttempt(attempt.id);
  } catch (_) {
    // The next simulacro saved replaces it anyway.
  }
}
