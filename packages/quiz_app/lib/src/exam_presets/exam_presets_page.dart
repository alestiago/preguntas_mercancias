import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../shared/exam_settings.dart';
import '../shared/widgets/async_state_view.dart';
import 'cubit/exam_presets_cubit.dart';
import 'exam_preset_editor_page.dart';
import '../navigation/app_page.dart';

/// The simulacro presets, from the settings: the official exam, which can't
/// change, then the user's presets to edit, delete or add to (ADR 0008).
class ExamPresetsPage extends StatelessWidget implements AppPage {
  /// Finds the menu button in tests.
  @visibleForTesting
  static const menuButtonKey = ValueKey('exam-presets-menu-button');

  /// Finds the menu item that restores the built-in presets in tests.
  @visibleForTesting
  static const restoreDefaultsItemKey = ValueKey(
    'exam-presets-restore-defaults-item',
  );

  /// Finds the button that creates a preset in tests.
  static const newButtonKey = ValueKey('exam-presets-new-button');

  /// Finds the button that confirms restoring the built-in presets in tests.
  @visibleForTesting
  static const confirmRestoreButtonKey = ValueKey(
    'confirm-restore-exam-presets-button',
  );

  /// Finds the preset [id], `official` for the official exam in tests.
  static ValueKey<String> presetKey(String id) => ValueKey('exam-preset-$id');

  const ExamPresetsPage({super.key});

  @override
  AnalyticsScreen get screen => AnalyticsScreen.examPresets;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExamPresetsCubit(
        examPresetRepository: context.read<ExamPresetRepository>(),
      )..watch(),
      child: const _ExamPresetsView(),
    );
  }
}

enum _ExamPresetsMenuAction { restoreDefaults }

class _ExamPresetsView extends StatelessWidget {
  const _ExamPresetsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(
        title: Text(l10n.examPresetsTitle),
        actions: [
          PopupMenuButton<_ExamPresetsMenuAction>(
            key: ExamPresetsPage.menuButtonKey,
            onSelected: (action) => switch (action) {
              _ExamPresetsMenuAction.restoreDefaults => _confirmRestore(
                context,
              ),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                key: ExamPresetsPage.restoreDefaultsItemKey,
                value: _ExamPresetsMenuAction.restoreDefaults,
                child: Text(l10n.examPresetsRestoreDefaults),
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
            key: ExamPresetsPage.newButtonKey,
            kind: AppButtonKind.secondary,
            onPressed: () => ExamPresetEditorPage.open(context),
            leading: const Icon(Icons.add),
            child: Text(l10n.examPresetsNew),
          ),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<ExamPresetsCubit, AsyncState<ExamPresetList>>(
          builder: (context, state) => AsyncStateView(
            state: state,
            failureMessage: Text(l10n.examPresetsLoadFailure),
            onRetry: context.read<ExamPresetsCubit>().watch,
            builder: (context, list) => _ExamPresetList(list: list),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ExamPresetsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(l10n.examPresetsRestoreConfirmationTitle),
      content: Text(l10n.examPresetsRestoreConfirmationMessage),
      cancelLabel: Text(l10n.cancel),
      confirmLabel: Text(
        l10n.examPresetsRestore,
        key: ExamPresetsPage.confirmRestoreButtonKey,
      ),
    );
    if (!confirmed) {
      return;
    }
    final restored = await cubit.restoreDefaults();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          restored ? l10n.examPresetsRestored : l10n.examPresetsWriteFailure,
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
    final l10n = AppLocalizations.of(context);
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
            l10n.examPresetsSubtitle,
            style: theme.typography.body.copyWith(
              height: 1.45,
              color: theme.colors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          AppListSection(
            children: [
              AppListRow(
                key: ExamPresetsPage.presetKey('official'),
                title: Text(l10n.officialExamName),
                subtitle: Text(
                  '${describeExamSettings(l10n, officialExam)}\n'
                  '${l10n.officialExamLocked}',
                ),
                trailing: Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: theme.colors.onSurfaceMuted,
                ),
              ),
              for (final preset in list.presets)
                AppListRow(
                  key: ExamPresetsPage.presetKey(preset.id),
                  title: Text(preset.name),
                  subtitle: Text(
                    describeExamSettings(l10n, preset.toExamSpecification()),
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
                l10n.examPresetsEmpty,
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
