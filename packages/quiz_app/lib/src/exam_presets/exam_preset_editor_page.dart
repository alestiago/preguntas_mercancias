import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../glossary/cubit/glossary_terms_cubit.dart';
import '../navigation/app_navigator.dart';
import '../premium/premium_sheet.dart';
import '../premium/widgets/premium_badge.dart';
import '../premium/widgets/premium_button.dart';
import '../shared/feature_availability.dart';
import '../shared/widgets/exam_settings_list.dart';
import '../shared/state/action_cubit.dart';
import 'cubit/custom_preset_access_cubit.dart';
import 'cubit/exam_draw_counts_cubit.dart';
import 'cubit/exam_preset_editor_cubit.dart';
import '../navigation/app_page.dart';
import 'widgets/exam_scoring_sheet.dart';

/// Creates a simulacro preset, or edits or deletes [preset].
///
/// The same page opens from the settings and from the simulacro setup (ADR
/// 0008). It pops with the saved preset, or with null when the preset was
/// deleted or nothing was saved.
///
/// Each rule is a row with its value, tagged when it differs from the
/// official exam's, and tapping it opens a sheet that changes it. The page
/// stays one screen long, and a change touches one rule at a time.
///
/// An app may make saving presets Premium (`Feature.customPreset`, ADR
/// 0012), new ones and changes to those that exist: every setting can still
/// be tried, and the save button asks for Premium, then saves once it is
/// bought. Deleting a preset is never limited.
class ExamPresetEditorPage extends StatelessWidget implements AppPage {
  /// Finds the button that deletes the preset in tests.
  @visibleForTesting
  static const deleteButtonKey = ValueKey('exam-preset-delete-button');

  /// Finds the name field in tests.
  static const nameFieldKey = ValueKey('exam-preset-name-field');

  /// Finds the row that opens the sheet with the number of questions in
  /// tests.
  static const questionCountRowKey = ValueKey('exam-preset-question-count');

  /// Finds the field with the number of questions, in its sheet, in tests.
  static const questionCountFieldKey = ValueKey(
    'exam-preset-question-count-field',
  );

  /// Finds the row that opens the sheet of which questions come out in
  /// tests.
  static const drawRowKey = ValueKey('exam-preset-draw');

  /// Finds the choice of [draw], in its sheet, in tests.
  static ValueKey<String> drawOptionKey(ExamDraw draw) =>
      ValueKey('exam-preset-draw-${_drawName(draw)}');

  /// Finds the row that opens the sheet of when answers are corrected in
  /// tests.
  static const feedbackRowKey = ValueKey('exam-preset-feedback');

  /// Finds the choice of correcting each answer at once, or at the end, in
  /// its sheet, in tests.
  static ValueKey<String> feedbackOptionKey({required bool immediate}) =>
      ValueKey('exam-preset-feedback-${immediate ? 'immediate' : 'end'}');

  /// Finds the row that opens the sheet with the points in tests.
  static const scoringRowKey = ValueKey('exam-preset-scoring');

  /// Finds the row with the switch for the definitions of terms in tests.
  static const termDefinitionsSwitchKey = ValueKey(
    'exam-preset-term-definitions-switch',
  );

  /// Finds the button that closes the open sheet in tests.
  static const sheetDoneButtonKey = ValueKey('exam-preset-sheet-done');

  /// Finds the save button in tests. When saving needs Premium, it offers
  /// Premium instead.
  static const saveButtonKey = ValueKey('exam-preset-save-button');

  /// Finds the note that saving is Premium in tests.
  @visibleForTesting
  static const savePremiumNoteKey = ValueKey('exam-preset-save-premium-note');

  /// Finds the button that confirms deleting the preset in tests.
  @visibleForTesting
  static const confirmDeleteButtonKey = ValueKey(
    'confirm-delete-exam-preset-button',
  );

  const ExamPresetEditorPage({super.key, this.preset});

  /// The preset to edit, or null to create one.
  final ExamPreset? preset;

  /// The most questions a preset may ask for. A simulacro has fewer when the
  /// bank or the search has fewer.
  static const maxQuestionCount = 999;

  /// The question count of a new preset.
  static const defaultQuestionCount = 30;

  /// Opens the editor and returns the preset it saved, if any.
  static Future<ExamPreset?> open(BuildContext context, {ExamPreset? preset}) {
    return AppNavigator.push<ExamPreset>(
      context,
      ExamPresetEditorPage(preset: preset),
    );
  }

  @override
  AnalyticsScreen get screen => AnalyticsScreen.examPresetEditor;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ExamPresetEditorCubit(
            examPresetRepository: context.read<ExamPresetRepository>(),
            preset: preset,
          ),
        ),
        BlocProvider(
          create: (context) => CustomPresetAccessCubit(
            entitlementRepository: context.read<EntitlementRepository>(),
          )..watch(),
        ),
        BlocProvider(
          create: (context) => ExamDrawCountsCubit(
            questionBank: context.read<QuestionBankRepository>(),
            studyProgressRepository: context.read<StudyProgressRepository>(),
          )..load(),
        ),
      ],
      child: _ExamPresetEditorView(
        preset: preset,
        officialExam: context.read<QuizAppConfiguration>().mainExam,
      ),
    );
  }
}

class _ExamPresetEditorView extends StatefulWidget {
  const _ExamPresetEditorView({
    required this.preset,
    required this.officialExam,
  });

  final ExamPreset? preset;

  /// The rules a rule is compared to, to tag those that differ.
  final ExamSpecification officialExam;

  @override
  State<_ExamPresetEditorView> createState() => _ExamPresetEditorViewState();
}

class _ExamPresetEditorViewState extends State<_ExamPresetEditorView> {
  late final TextEditingController _nameController;
  late int _questionCount;
  late bool _immediateFeedback;
  late ExamDraw _draw;
  late PointsExamScoring _scoring;
  late ExamTermDefinitions _termDefinitions;

  @override
  void initState() {
    super.initState();
    final preset = widget.preset;
    _nameController = TextEditingController(text: preset?.name ?? '');
    _questionCount =
        preset?.questionCount ?? ExamPresetEditorPage.defaultQuestionCount;
    _immediateFeedback = preset?.feedback is ImmediateExamFeedback;
    _draw = preset?.draw ?? const BalancedBySectionExamDraw();
    _termDefinitions =
        preset?.termDefinitions ?? const AvailableExamTermDefinitions();
    _scoring = switch (preset?.scoring ?? const PointsExamScoring()) {
      final PointsExamScoring scoring => scoring,
    };
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  ExamFeedback get _feedback => _immediateFeedback
      ? const ImmediateExamFeedback()
      : const EndOfExamFeedback();

  Future<void> _editQuestionCount() {
    return AppSheet.show<void>(
      context,
      builder: (_) => _QuestionCountSheet(
        count: _questionCount,
        officialCount: widget.officialExam.questionCount,
        onChanged: (count) => setState(() => _questionCount = count),
      ),
    );
  }

  Future<void> _editDraw() {
    final counts = context.read<ExamDrawCountsCubit>();
    return AppSheet.show<void>(
      context,
      builder: (_) => BlocProvider.value(
        value: counts,
        child: _DrawSheet(
          draw: _draw,
          onChanged: (draw) => setState(() => _draw = draw),
        ),
      ),
    );
  }

  Future<void> _editFeedback() {
    return AppSheet.show<void>(
      context,
      builder: (_) => _FeedbackSheet(
        immediate: _immediateFeedback,
        onChanged: (value) => setState(() => _immediateFeedback = value),
      ),
    );
  }

  Future<void> _editScoring() {
    return ExamScoringSheet.show(
      context,
      scoring: _scoring,
      official: widget.officialExam.scoring,
      onChanged: (scoring) => setState(() => _scoring = scoring),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preset = widget.preset;
    final official = widget.officialExam;
    const sectionSpacing = SizedBox(height: AppSpacing.space24);
    // Only a bank with terms has definitions to hide (ADR 0010).
    final hasGlossary = context.select(
      (GlossaryTermsCubit cubit) => cubit.state.terms.isNotEmpty,
    );
    final countChanged = _questionCount != official.questionCount;
    final drawChanged = _draw != official.draw;
    final feedbackChanged = _feedback != official.feedback;
    final scoringChanged = _scoring != official.scoring;
    final termDefinitionsAvailable = switch (_termDefinitions) {
      AvailableExamTermDefinitions() => true,
      HiddenExamTermDefinitions() => false,
    };
    void setTermDefinitions(bool available) => setState(
      () => _termDefinitions = available
          ? const AvailableExamTermDefinitions()
          : const HiddenExamTermDefinitions(),
    );

    return _WriteFailedListener(
      onFailed: (context) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.examPresetsWriteFailure))),
      child: _Layout(
        title: Text(
          preset == null ? l10n.examPresetsNew : l10n.examPresetEditorEditTitle,
        ),
        actions: [
          if (preset != null)
            _DeleteButton(onPressed: () => _confirmDelete(context, preset)),
        ],
        footer: _SaveFooter(
          isNew: preset == null,
          onSave: () => _save(context),
          onUnlock: (locked) => _unlock(context, locked),
        ),
        children: [
          _NameCard(
            controller: _nameController,
            hint: Text(_defaultName(l10n)),
          ),
          sectionSpacing,
          ExamSettingsGroup(
            label: Text(l10n.examPresetQuestionsSection),
            rows: [
              ExamSettingRow(
                key: ExamPresetEditorPage.questionCountRowKey,
                label: Text(l10n.examPresetQuestionCountRowLabel),
                value: [Text(l10n.examQuestionCount(_questionCount))],
                changed: countChanged,
                onTap: _editQuestionCount,
              ),
              ExamSettingRow(
                key: ExamPresetEditorPage.drawRowKey,
                label: Text(l10n.examPresetDrawRowLabel),
                value: [Text(_drawTitle(l10n, _draw))],
                changed: drawChanged,
                onTap: _editDraw,
              ),
            ],
          ),
          sectionSpacing,
          ExamSettingsGroup(
            label: Text(l10n.examPresetDuringExamSection),
            rows: [
              ExamSettingRow(
                key: ExamPresetEditorPage.feedbackRowKey,
                label: Text(l10n.examPresetFeedbackRowLabel),
                value: [
                  Text(
                    _immediateFeedback
                        ? l10n.examSettingsFeedbackImmediate
                        : l10n.examSettingsFeedbackEndOfExam,
                  ),
                ],
                changed: feedbackChanged,
                onTap: _editFeedback,
              ),
              ExamSettingRow(
                key: ExamPresetEditorPage.scoringRowKey,
                label: Text(l10n.examSettingsScoringTitle),
                value: examScoringParts(l10n, _scoring),
                changed: scoringChanged,
                onTap: _editScoring,
              ),
              if (hasGlossary)
                _SwitchRow(
                  key: ExamPresetEditorPage.termDefinitionsSwitchKey,
                  title: Text(l10n.examPresetTermDefinitionsTitle),
                  subtitle: Text(
                    termDefinitionsAvailable
                        ? l10n.examPresetTermDefinitionsOn
                        : l10n.examPresetTermDefinitionsOff,
                  ),
                  value: termDefinitionsAvailable,
                  onChanged: setTermDefinitions,
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// The name used when none is typed, such as "45 preguntas".
  String _defaultName(AppLocalizations l10n) {
    return l10n.examQuestionCount(_questionCount);
  }

  Future<void> _save(BuildContext context) async {
    final editor = context.read<ExamPresetEditorCubit>();
    // Saving may cost a use, or need Premium (ADR 0012). When it may not,
    // the footer already asks for Premium.
    if (!await context.read<CustomPresetAccessCubit>().claimSave()) {
      return;
    }
    if (!context.mounted) return;
    final typedName = _nameController.text.trim();
    final saved = await editor.save(
      name: typedName.isEmpty
          ? _defaultName(AppLocalizations.of(context))
          : typedName,
      questionCount: _questionCount,
      feedback: _feedback,
      scoring: _scoring,
      draw: _draw,
      termDefinitions: _termDefinitions,
    );
    if (saved != null && context.mounted) {
      AppNavigator.pop(context, saved);
    }
  }

  /// Offers what unlocks saving, and saves once it is unlocked: the user
  /// tapped to save.
  Future<void> _unlock(BuildContext context, FeatureLocked locked) async {
    final unlocked = await PremiumSheet.show(
      context,
      feature: locked.feature,
      entitlement: locked.entitlement,
    );
    if (unlocked && context.mounted) {
      await _save(context);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ExamPreset preset) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ExamPresetEditorCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(l10n.examPresetDeleteConfirmationTitle(preset.name)),
      content: Text(l10n.examPresetDeleteConfirmationMessage),
      cancelLabel: Text(l10n.cancel),
      confirmLabel: Text(
        l10n.examPresetDeleteConfirm,
        key: ExamPresetEditorPage.confirmDeleteButtonKey,
      ),
    );
    if (confirmed && await cubit.delete() && context.mounted) {
      AppNavigator.pop(context);
    }
  }
}

/// Calls [onFailed] each time saving or deleting the preset fails.
class _WriteFailedListener
    extends BlocListener<ExamPresetEditorCubit, ActionStatus> {
  _WriteFailedListener({
    required void Function(BuildContext context) onFailed,
    super.child,
  }) : super(
         listenWhen: (_, status) => status == ActionStatus.failure,
         listener: (context, _) => onFailed(context),
       );
}

/// The choices of «Cuáles salen», in the order of their sheet.
const _draws = [
  BalancedBySectionExamDraw(),
  UnansweredFirstExamDraw(),
  MistakesFirstExamDraw(),
];

/// A name for [draw] in keys.
String _drawName(ExamDraw draw) => switch (draw) {
  BalancedBySectionExamDraw() => 'balanced',
  UnansweredFirstExamDraw() => 'unanswered-first',
  MistakesFirstExamDraw() => 'mistakes-first',
};

String _drawTitle(AppLocalizations l10n, ExamDraw draw) => switch (draw) {
  BalancedBySectionExamDraw() => l10n.examPresetDrawBalancedTitle,
  UnansweredFirstExamDraw() => l10n.examPresetDrawUnansweredFirstTitle,
  MistakesFirstExamDraw() => l10n.examPresetDrawMistakesFirstTitle,
};

/// The editor's page: a top bar with [title] and [actions], the fields in
/// [children], which scroll, and the [footer] fixed below them, stretched to
/// the width of the content.
class _Layout extends StatelessWidget {
  const _Layout({
    required this.title,
    required this.actions,
    required this.children,
    required this.footer,
  });

  final Widget title;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: title, actions: actions),
      body: SafeArea(
        child: AppContentFrame(
          child: ListView(
            padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
            children: children,
          ),
        ),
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
          // As wide as the frame lets it, like the app's other main buttons.
          child: SizedBox(width: double.infinity, child: footer),
        ),
      ),
    );
  }
}

/// Disabled while the preset is being saved or deleted.
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final inProgress = context.select(
      (ExamPresetEditorCubit cubit) => cubit.state == ActionStatus.inProgress,
    );

    return IconButton(
      key: ExamPresetEditorPage.deleteButtonKey,
      tooltip: AppLocalizations.of(context).examPresetDelete,
      onPressed: inProgress ? null : onPressed,
      icon: const Icon(Icons.delete_outline),
    );
  }
}

/// Disabled while the preset is being saved or deleted.
class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final inProgress = context.select(
      (ExamPresetEditorCubit cubit) => cubit.state == ActionStatus.inProgress,
    );

    return AppButton(
      key: ExamPresetEditorPage.saveButtonKey,
      onPressed: inProgress ? null : onPressed,
      child: Text(AppLocalizations.of(context).examPresetSave),
    );
  }
}

/// The editor's footer: the save button. When saving is Premium's it is a
/// [PremiumButton]: locked, with a note, it offers Premium; for a user who
/// bought it, it saves at once.
class _SaveFooter extends StatelessWidget {
  const _SaveFooter({
    required this.isNew,
    required this.onSave,
    required this.onUnlock,
  });

  /// Whether the preset is new, rather than one that exists being changed.
  final bool isNew;
  final VoidCallback onSave;
  final ValueChanged<FeatureLocked> onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final availability = context.watch<CustomPresetAccessCubit>().state;
    final inProgress = context.select(
      (ExamPresetEditorCubit cubit) => cubit.state == ActionStatus.inProgress,
    );

    return switch (availability) {
      FeatureAvailable(grantedBy: _?) => PremiumButton(
        key: ExamPresetEditorPage.saveButtonKey,
        onPressed: inProgress ? null : onSave,
        child: Text(l10n.examPresetSave),
      ),
      FeatureAvailable() => _SaveButton(onPressed: onSave),
      final FeatureLocked locked => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PremiumNote(
            text: Text(
              isNew
                  ? l10n.examPresetSavePremium
                  : l10n.examPresetSaveChangesPremium,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          PremiumButton(
            key: ExamPresetEditorPage.saveButtonKey,
            onPressed: inProgress ? null : () => onUnlock(locked),
            child: Text(l10n.examPresetSave),
          ),
        ],
      ),
      // The app turned it off for good: nothing would unlock it.
      null => AppButton(
        key: ExamPresetEditorPage.saveButtonKey,
        onPressed: null,
        child: Text(l10n.examPresetSave),
      ),
    };
  }
}

/// [text], such as "Guardar tus propias plantillas es Premium.", with the
/// Premium badge.
class _PremiumNote extends StatelessWidget {
  const _PremiumNote({required this.text});

  final Widget text;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // The text says it already.
        const ExcludeSemantics(child: PremiumBadge(size: 20)),
        const SizedBox(width: AppSpacing.space8),
        Flexible(
          child: KeyedSubtree(
            key: ExamPresetEditorPage.savePremiumNoteKey,
            child: DefaultTextStyle.merge(
              style: theme.typography.label.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.onSurfaceMuted,
              ),
              child: text,
            ),
          ),
        ),
      ],
    );
  }
}

/// The name field on a muted card.
class _NameCard extends StatelessWidget {
  const _NameCard({required this.controller, required this.hint});

  final TextEditingController controller;

  /// The name the preset gets when none is typed.
  final Widget hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return AppSurface(
      style: AppSurfaceStyle(color: colors.surfaceMuted, side: BorderSide.none),
      child: AppTextField(
        key: ExamPresetEditorPage.nameFieldKey,
        label: Text(l10n.examPresetNameOptionalLabel),
        controller: controller,
        textCapitalization: TextCapitalization.sentences,
        hint: hint,
      ),
    );
  }
}

/// A choice that a switch turns on and off: [title], with [subtitle] below
/// saying what the current choice does. Tapping the row flips it too.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Widget title;
  final Widget subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);

    return AppListRow(
      title: title,
      subtitle: subtitle,
      trailing: AppSwitch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
      showsChevron: false,
      style: AppListRowStyle(
        padding: ExamSettingRow.padding,
        titleTextStyle: theme.typography.body.copyWith(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: theme.colors.onSurface,
        ),
      ),
    );
  }
}

/// The content of a sheet that changes one rule: [title], [child], and
/// «Listo», which closes it. Each change in [child] applies at once, so
/// closing it any way keeps them. It can't be closed with «Listo» while
/// [canClose] is false, as while [child] holds a number out of range.
class _SettingSheet extends StatelessWidget {
  const _SettingSheet({
    required this.title,
    required this.child,
    this.canClose = true,
  });

  final Widget title;
  final Widget child;
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);

    return Padding(
      // The number of questions is typed in its sheet.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: theme.typography.heading,
                child: title,
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            child,
            const SizedBox(height: AppSpacing.space20),
            AppButton(
              key: ExamPresetEditorPage.sheetDoneButtonKey,
              onPressed: canClose ? () => Navigator.of(context).pop() : null,
              child: Text(l10n.examPresetSheetDone),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet with the number of questions: a big number that can be typed,
/// buttons that move it by five, and shortcuts to common sizes. Each number
/// in range reaches [onChanged] at once.
class _QuestionCountSheet extends StatefulWidget {
  const _QuestionCountSheet({
    required this.count,
    required this.officialCount,
    required this.onChanged,
  });

  final int count;
  final int officialCount;
  final ValueChanged<int> onChanged;

  @override
  State<_QuestionCountSheet> createState() => _QuestionCountSheetState();
}

class _QuestionCountSheetState extends State<_QuestionCountSheet> {
  /// How much the buttons move the number.
  static const _step = 5;

  late final _controller = TextEditingController(text: '${widget.count}');

  /// The last number in range, which the buttons move from.
  late int _count = widget.count;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The typed number, or null when it is out of range.
  int? get _typed {
    final count = int.tryParse(_controller.text);
    return count != null &&
            count >= 1 &&
            count <= ExamPresetEditorPage.maxQuestionCount
        ? count
        : null;
  }

  void _typedChanged() {
    final typed = _typed;
    setState(() => _count = typed ?? _count);
    if (typed != null) widget.onChanged(typed);
  }

  void _set(int count) {
    _controller.value = TextEditingValue(
      text: '$count',
      selection: TextSelection.collapsed(offset: '$count'.length),
    );
    _typedChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final typed = _typed;
    final shortcuts = {10, 50, 100, widget.officialCount}.toList()..sort();
    final note = theme.typography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: colors.onSurfaceMuted,
    );

    return _SettingSheet(
      title: Text(l10n.examPresetQuestionCountSheetTitle),
      canClose: typed != null,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundIconButton(
                tooltip: l10n.examPresetQuestionCountDecrease,
                icon: const Icon(Icons.remove),
                onPressed: _count > 1
                    ? () => _set((_count - _step).clamp(1, _count))
                    : null,
              ),
              const SizedBox(width: AppSpacing.space20),
              SizedBox(
                width: 128,
                // Already large, the number keeps its size with large text,
                // so that three digits fit.
                child: MediaQuery.withNoTextScaling(
                  child: AppTextField(
                    key: ExamPresetEditorPage.questionCountFieldKey,
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(
                        '${ExamPresetEditorPage.maxQuestionCount}'.length,
                      ),
                    ],
                    textAlign: TextAlign.center,
                    onChanged: (_) => _typedChanged(),
                    semanticLabel: l10n.examPresetQuestionCountLabel,
                    style: AppTextFieldStyle(
                      textStyle: theme.typography.display.copyWith(
                        fontSize: 44,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      // An outline shows only while it is typed in.
                      borderColor: const Color(0x00000000),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space4,
                      ),
                      height: 64,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space20),
              _RoundIconButton(
                tooltip: l10n.examPresetQuestionCountIncrease,
                icon: const Icon(Icons.add),
                onPressed: _count < ExamPresetEditorPage.maxQuestionCount
                    ? () => _set(
                        (_count + _step).clamp(
                          _count,
                          ExamPresetEditorPage.maxQuestionCount,
                        ),
                      )
                    : null,
              ),
            ],
          ),
          Text(
            typed == null
                ? l10n.examPresetQuestionCountError(
                    ExamPresetEditorPage.maxQuestionCount,
                  )
                : l10n.examPresetQuestionCountUnit(typed),
            textAlign: TextAlign.center,
            style: typed == null
                ? note.copyWith(color: colors.incorrect)
                : note,
          ),
          const SizedBox(height: AppSpacing.space16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.space8,
            runSpacing: AppSpacing.space8,
            children: [
              for (final shortcut in shortcuts)
                _CountShortcut(
                  selected: typed == shortcut,
                  onTap: () => _set(shortcut),
                  child: Text('$shortcut'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Text(
            l10n.examPresetOfficialQuestionCount(widget.officialCount),
            textAlign: TextAlign.center,
            style: note,
          ),
        ],
      ),
    );
  }
}

/// A round outlined button with [icon], disabled when [onPressed] is null.
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;

    return IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 22,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(52),
        foregroundColor: colors.onSurface,
        disabledForegroundColor: colors.outlineStrong,
        side: BorderSide(color: colors.outline),
      ),
      icon: icon,
    );
  }
}

/// A common number of questions, such as 50, that sets it in one tap.
class _CountShortcut extends StatelessWidget {
  const _CountShortcut({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? colors.accentContainer : colors.surface,
          shape: StadiumBorder(
            side: BorderSide(color: selected ? colors.accent : colors.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppLayout.minTouchTarget,
                minHeight: AppLayout.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space16,
                ),
                child: Center(
                  widthFactor: 1,
                  child: DefaultTextStyle.merge(
                    style: theme.typography.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? colors.onAccentContainer
                          : colors.onSurface,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sheet of «Cuáles salen»: each draw with what it favors and how many
/// of the bank's questions that is. While they are counted, or when counting
/// fails, no count shows.
class _DrawSheet extends StatefulWidget {
  const _DrawSheet({required this.draw, required this.onChanged});

  final ExamDraw draw;
  final ValueChanged<ExamDraw> onChanged;

  @override
  State<_DrawSheet> createState() => _DrawSheetState();
}

class _DrawSheetState extends State<_DrawSheet> {
  late ExamDraw _draw = widget.draw;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final counts = context.watch<ExamDrawCountsCubit>().state.valueOrNull;
    final muted = theme.typography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: theme.colors.onSurfaceMuted,
    );

    return _SettingSheet(
      title: Text(l10n.examPresetDrawRowLabel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space8,
        children: [
          for (final draw in _draws)
            AppChoiceTile(
              key: ExamPresetEditorPage.drawOptionKey(draw),
              state: draw == _draw
                  ? AppChoiceState.selected
                  : AppChoiceState.idle,
              onTap: () {
                setState(() => _draw = draw);
                widget.onChanged(draw);
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.space8,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.space2,
                      children: [
                        Text(
                          _drawTitle(l10n, draw),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(switch (draw) {
                          BalancedBySectionExamDraw() =>
                            l10n.examPresetDrawBalancedDescription,
                          UnansweredFirstExamDraw() =>
                            l10n.examPresetDrawUnansweredFirstDescription,
                          MistakesFirstExamDraw() =>
                            l10n.examPresetDrawMistakesFirstDescription,
                        }, style: muted),
                      ],
                    ),
                  ),
                  if (counts?.of(draw) case final count?)
                    Text(l10n.examQuestionCount(count), style: muted),
                ],
              ),
            ),
          _Caption(child: Text(l10n.examPresetDrawFallback)),
        ],
      ),
    );
  }
}

/// The sheet of when answers are corrected: at the end, as in the exam, or
/// at each question.
class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet({required this.immediate, required this.onChanged});

  final bool immediate;
  final ValueChanged<bool> onChanged;

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  late bool _immediate = widget.immediate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _SettingSheet(
      title: Text(l10n.examPresetFeedbackSheetTitle),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmentedControl(
            segments: [
              Text(
                l10n.examSettingsFeedbackEndOfExam,
                key: ExamPresetEditorPage.feedbackOptionKey(immediate: false),
              ),
              Text(
                l10n.examSettingsFeedbackImmediate,
                key: ExamPresetEditorPage.feedbackOptionKey(immediate: true),
              ),
            ],
            selectedIndex: _immediate ? 1 : 0,
            onChanged: (index) {
              setState(() => _immediate = index == 1);
              widget.onChanged(_immediate);
            },
          ),
          const SizedBox(height: AppSpacing.space8),
          _Caption(
            child: Text(
              _immediate
                  ? l10n.examPresetFeedbackImmediateDescription
                  : l10n.examPresetFeedbackEndOfExamDescription,
            ),
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return DefaultTextStyle.merge(
      style: theme.typography.body.copyWith(
        fontSize: 13.5,
        color: theme.colors.onSurfaceMuted,
      ),
      child: child,
    );
  }
}
