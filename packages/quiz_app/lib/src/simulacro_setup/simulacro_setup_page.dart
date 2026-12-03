import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../app/widgets/load_failure_panel.dart';
import '../exam_attempts/exam_attempt_actions.dart';
import '../exam_attempts/widgets/pending_simulacro_card.dart';
import '../exam_presets/exam_preset_editor_page.dart';
import '../exam_presets/exam_settings_text.dart';
import '../navigation/app_navigator.dart';
import '../practice/practice_launch.dart';
import '../practice/practice_page.dart';
import '../practice/simulacro_origin.dart';
import '../practice_summary/practice_summary_page.dart';
import '../settings/bloc/settings_bloc.dart';
import 'cubit/simulacro_setup_cubit.dart';
import 'searched_questions.dart';
import 'simulacro_option.dart';

/// Chooses how the next simulacro is: the official exam or one of the user's
/// presets (ADR 0008). It draws from [catalog], or from [searchedQuestions]
/// when a search started it.
class SimulacroSetupPage extends StatelessWidget {
  const SimulacroSetupPage({
    super.key,
    required this.catalog,
    this.searchedQuestions,
    this.summaryReturnDestination = PracticeSummaryReturnDestination.home,
  });

  final QuestionCatalog catalog;

  /// The matches of the search that started the setup, if any.
  final SearchedQuestions? searchedQuestions;

  /// Where the summary of the simulacro goes back to.
  final PracticeSummaryReturnDestination summaryReturnDestination;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SimulacroSetupCubit(
        examPresetStore: context.read<ExamPresetStore>(),
        officialExam: context.read<QuizAppConfiguration>().mainExam,
        matchCount: searchedQuestions?.questions.length,
      )..watch(),
      child: _SimulacroSetupView(page: this),
    );
  }
}

class _SimulacroSetupView extends StatelessWidget {
  const _SimulacroSetupView({required this.page});

  final SimulacroSetupPage page;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.simulacroSetupTitle)),
      body: SafeArea(
        child: BlocBuilder<SimulacroSetupCubit, SimulacroSetupState>(
          builder: (context, state) => switch (state) {
            SimulacroSetupLoading() => const AppLoadingIndicator(),
            SimulacroSetupFailure() => LoadFailurePanel(
              message: Text(localizations.examPresetsLoadFailure),
              onRetry: () => context.read<SimulacroSetupCubit>().watch(),
            ),
            final SimulacroSetupReady ready => _SimulacroSetupContent(
              state: ready,
              page: page,
              onStart: (option) => _start(context, option),
            ),
          },
        ),
      ),
    );
  }

  /// Replaces this page with the simulacro, so its summary goes back to
  /// where the setup was opened from. A simulacro in progress must be
  /// discarded first (ADR 0009).
  Future<void> _start(BuildContext context, SimulacroOption option) async {
    if (!await confirmReplacingExamAttempt(context) || !context.mounted) {
      return;
    }
    final searched = page.searchedQuestions;
    final exam = option.exam;
    final questions = drawExamQuestions(
      exam,
      searched == null ? page.catalog : QuestionCatalog(searched.questions),
      random: context.read<Random>(),
    );
    context.read<SimulacroSetupCubit>().recordStarted(option);
    AppNavigator.replace<void, void>(
      context,
      QuestionPracticePage(
        launch: practiceLaunchFactory.simulacro(
          exam: exam,
          questions: questions,
          origin: SimulacroOrigin(
            presetName: option.presetName,
            searchText: searched?.text,
          ),
          shuffleAnswers: context
              .read<SettingsBloc>()
              .state
              .answerShuffleEnabled,
        ),
        summaryReturnDestination: page.summaryReturnDestination,
      ),
    );
  }
}

class _SimulacroSetupContent extends StatelessWidget {
  const _SimulacroSetupContent({
    required this.state,
    required this.page,
    required this.onStart,
  });

  final SimulacroSetupReady state;
  final SimulacroSetupPage page;
  final ValueChanged<SimulacroOption> onStart;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final selected = state.selectedOption;
    final searched = page.searchedQuestions;

    return AppContentFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                PendingSimulacroSection(
                  catalog: page.catalog,
                  replacesRoute: true,
                  summaryReturnDestination: page.summaryReturnDestination,
                  padding: const EdgeInsets.fromLTRB(
                    AppLayout.pageHorizontalInset,
                    8,
                    AppLayout.pageHorizontalInset,
                    8,
                  ),
                ),
                if (searched != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppLayout.pageHorizontalInset,
                      8,
                      AppLayout.pageHorizontalInset,
                      8,
                    ),
                    child: Text(
                      localizations.simulacroSetupSearchSummary(
                        searched.questions.length,
                        searched.text.trim(),
                      ),
                      key: const ValueKey('simulacro-setup-search-summary'),
                    ),
                  ),
                for (final option in state.options)
                  _SimulacroOptionTile(
                    option: option,
                    isSelected: option.id == state.selectedId,
                    onSelected: () =>
                        context.read<SimulacroSetupCubit>().select(option.id),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppLayout.pageHorizontalInset,
                    vertical: 8,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const ValueKey('simulacro-setup-new-preset-button'),
                      onPressed: () => _createPreset(context),
                      icon: const Icon(Icons.add),
                      label: Text(localizations.examPresetsNew),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
            child: FilledButton(
              key: const ValueKey('simulacro-setup-start-button'),
              onPressed: selected == null ? null : () => onStart(selected),
              child: Text(localizations.simulacroSetupStart),
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the editor, and selects the preset it creates.
  Future<void> _createPreset(BuildContext context) async {
    final cubit = context.read<SimulacroSetupCubit>();
    final preset = await ExamPresetEditorPage.open(context);
    if (preset != null) {
      cubit.select(preset.id);
    }
  }
}

class _SimulacroOptionTile extends StatelessWidget {
  const _SimulacroOptionTile({
    required this.option,
    required this.isSelected,
    required this.onSelected,
  });

  final SimulacroOption option;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final exam = option.exam;
    final title = switch (option) {
      OfficialExamOption() => localizations.officialExamName,
      PresetOption(:final preset) => preset.name,
      AllMatchesOption() => localizations.simulacroSetupAllMatches,
    };
    final settings = describeExamSettings(
      localizations,
      questionCount: exam.questionCount,
      feedback: exam.feedback,
    );

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: ListTile(
        key: ValueKey('simulacro-option-${option.id}'),
        enabled: option.isAvailable,
        selected: isSelected,
        onTap: onSelected,
        leading: Icon(
          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        ),
        title: Text(title),
        subtitle: Text(
          option.isAvailable
              ? settings
              : '$settings\n${localizations.simulacroSetupNotEnoughQuestions}',
        ),
        trailing: option is OfficialExamOption
            ? Tooltip(
                message: localizations.officialExamLocked,
                child: const Icon(Icons.lock_outline),
              )
            : null,
      ),
    );
  }
}
