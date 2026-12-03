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
      appBar: AppBar(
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
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('exam-presets-new-button'),
        onPressed: () => ExamPresetEditorPage.open(context),
        icon: const Icon(Icons.add),
        label: Text(localizations.examPresetsNew),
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

    return AppContentFrame(
      child: ListView(
        // Room for the floating button over the last preset.
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.pageHorizontalInset,
              16,
              AppLayout.pageHorizontalInset,
              8,
            ),
            child: Text(localizations.examPresetsSubtitle),
          ),
          ListTile(
            key: const ValueKey('exam-preset-official'),
            leading: const Icon(Icons.verified_outlined),
            title: Text(localizations.officialExamName),
            subtitle: Text(
              '${describeExamSettings(localizations, questionCount: officialExam.questionCount, feedback: officialExam.feedback)}\n'
              '${localizations.officialExamLocked}',
            ),
            trailing: const Icon(Icons.lock_outline),
          ),
          const Divider(height: 1),
          if (list.presets.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
              child: Text(
                localizations.examPresetsEmpty,
                key: const ValueKey('exam-presets-empty'),
              ),
            ),
          for (final preset in list.presets) ...[
            ListTile(
              key: ValueKey('exam-preset-${preset.id}'),
              leading: const Icon(Icons.tune),
              title: Text(preset.name),
              subtitle: Text(
                describeExamSettings(
                  localizations,
                  questionCount: preset.questionCount,
                  feedback: preset.feedback,
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => ExamPresetEditorPage.open(context, preset: preset),
            ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
