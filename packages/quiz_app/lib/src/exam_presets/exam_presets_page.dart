import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../app/widgets/load_failure_panel.dart';
import 'cubit/exam_presets_cubit.dart';
import 'exam_preset_editor_page.dart';
import 'exam_settings_text.dart';

/// The simulacro presets, from the settings: the official exam, which can't
/// change, then the user's presets to edit, delete or add to (ADR 0008).
class ExamPresetsPage extends StatelessWidget {
  const ExamPresetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ExamPresetsCubit(examPresetStore: context.read<ExamPresetStore>())
            ..watch(),
      child: const _ExamPresetsView(),
    );
  }
}

enum _ExamPresetsMenuAction { restoreDefaults }

class _ExamPresetsView extends StatelessWidget {
  const _ExamPresetsView();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(
        title: Text(localizations.examPresetsTitle),
        actions: [
          PopupMenuButton<_ExamPresetsMenuAction>(
            key: const ValueKey('exam-presets-menu-button'),
            onSelected: (action) => switch (action) {
              _ExamPresetsMenuAction.restoreDefaults => _confirmRestore(
                context,
              ),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                key: const ValueKey('exam-presets-restore-defaults-item'),
                value: _ExamPresetsMenuAction.restoreDefaults,
                child: Text(localizations.examPresetsRestoreDefaults),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: AppContentFrame(
          heightFactor: 1,
          style: const AppContentFrameStyle(
            padding: EdgeInsets.fromLTRB(
              AppLayout.pageHorizontalInset,
              AppSpacing.space8,
              AppLayout.pageHorizontalInset,
              AppSpacing.space20,
            ),
          ),
          child: AppButton(
            key: const ValueKey('exam-presets-new-button'),
            kind: AppButtonKind.secondary,
            onPressed: () => ExamPresetEditorPage.open(context),
            leading: const Icon(Icons.add),
            child: Text(localizations.examPresetsNew),
          ),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<ExamPresetsCubit, AsyncState<ExamPresetList>>(
          builder: (context, state) => switch (state) {
            AsyncLoading() => const AppLoadingIndicator(),
            AsyncFailure() => LoadFailurePanel(
              message: Text(localizations.examPresetsLoadFailure),
              onRetry: () => context.read<ExamPresetsCubit>().watch(),
            ),
            AsyncData(value: final list) => _ExamPresetList(list: list),
          },
        ),
      ),
    );
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final localizations = AppLocalizations.of(context);
    final cubit = context.read<ExamPresetsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(localizations.examPresetsRestoreConfirmationTitle),
      content: Text(localizations.examPresetsRestoreConfirmationMessage),
      cancelLabel: Text(localizations.cancel),
      confirmLabel: Text(
        localizations.examPresetsRestore,
        key: const ValueKey('confirm-restore-exam-presets-button'),
      ),
    );
    if (!confirmed) {
      return;
    }
    final restored = await cubit.restoreDefaults();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          restored
              ? localizations.examPresetsRestored
              : localizations.examPresetsWriteFailure,
        ),
      ),
    );
  }
}

class _ExamPresetList extends StatelessWidget {
  const _ExamPresetList({required this.list});

  final ExamPresetList list;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final officialExam = context.read<QuizAppConfiguration>().mainExam;

    final theme = UiKitTheme.of(context);

    return AppContentFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space8,
          AppLayout.pageHorizontalInset,
          AppSpacing.space24,
        ),
        children: [
          Text(
            localizations.examPresetsSubtitle,
            style: theme.typography.body.copyWith(
              height: 1.45,
              color: theme.colors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          AppListSection(
            children: [
              AppListRow(
                key: const ValueKey('exam-preset-official'),
                title: Text(localizations.officialExamName),
                subtitle: Text(
                  '${describeExamSettings(localizations, questionCount: officialExam.questionCount, feedback: officialExam.feedback)}\n'
                  '${localizations.officialExamLocked}',
                ),
                trailing: Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: theme.colors.onSurfaceMuted,
                ),
              ),
              for (final preset in list.presets)
                AppListRow(
                  key: ValueKey('exam-preset-${preset.id}'),
                  title: Text(preset.name),
                  subtitle: Text(
                    describeExamSettings(
                      localizations,
                      questionCount: preset.questionCount,
                      feedback: preset.feedback,
                    ),
                  ),
                  onTap: () =>
                      ExamPresetEditorPage.open(context, preset: preset),
                ),
            ],
          ),
          if (list.presets.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space16),
              child: Text(
                localizations.examPresetsEmpty,
                key: const ValueKey('exam-presets-empty'),
                style: theme.typography.body.copyWith(
                  color: theme.colors.onSurfaceMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
