import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:dart_kit/dart_kit.dart';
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
import '../shared/state/action_cubit.dart';
import 'cubit/exam_draw_counts_cubit.dart';
import 'cubit/exam_preset_editor_cubit.dart';
import '../navigation/app_page.dart';
import 'widgets/exam_scoring_sheet.dart';

/// Creates a simulacro preset, or edits or deletes [preset].
///
/// The same page opens from the settings and from the simulacro setup (ADR
/// 0008). It pops with the saved preset, or with null when the preset was
/// deleted or nothing was saved.
class ExamPresetEditorPage extends StatelessWidget implements AppPage {
  /// Finds the button that deletes the preset in tests.
  @visibleForTesting
  static const deleteButtonKey = ValueKey('exam-preset-delete-button');

  /// Finds the name field in tests.
  static const nameFieldKey = ValueKey('exam-preset-name-field');

  /// Finds the question count field in tests.
  static const questionCountFieldKey = ValueKey(
    'exam-preset-question-count-field',
  );

  /// Finds the switch for immediate feedback in tests.
  static const feedbackSwitchKey = ValueKey('exam-preset-feedback-switch');

  /// Finds the switch for the definitions of terms in tests.
  static const termDefinitionsSwitchKey = ValueKey(
    'exam-preset-term-definitions-switch',
  );

  /// Finds the control that chooses which questions come out in tests.
  static const drawControlKey = ValueKey('exam-preset-draw-control');

  /// Finds the button that restores a built-in preset in tests.
  @visibleForTesting
  static const resetButtonKey = ValueKey('exam-preset-reset-button');

  /// Finds the save button in tests.
  static const saveButtonKey = ValueKey('exam-preset-save-button');

  /// Finds the button that confirms deleting the preset in tests.
  @visibleForTesting
  static const confirmDeleteButtonKey = ValueKey(
    'confirm-delete-exam-preset-button',
  );

  /// Finds the box with the points of [field] in tests.
  static ValueKey<String> pointsKey(ExamScoringField field) =>
      ValueKey('exam-preset-${field.name}-points');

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

  /// The rules «Como el examen oficial» brings back.
  final ExamSpecification officialExam;

  @override
  State<_ExamPresetEditorView> createState() => _ExamPresetEditorViewState();
}

class _ExamPresetEditorViewState extends State<_ExamPresetEditorView> {
  late final TextEditingController _nameController;
  late final TextEditingController _questionCountController;
  late bool _immediateFeedback;
  late ExamDraw _draw;
  late PointsExamScoring _scoring;
  late ExamTermDefinitions _termDefinitions;

  /// Whether saving found the question count out of range. Its error shows
  /// from then until the count is fixed.
  var _questionCountChecked = false;

  @override
  void initState() {
    super.initState();
    final preset = widget.preset;
    _nameController = TextEditingController(text: preset?.name ?? '');
    _questionCountController = TextEditingController(
      text:
          '${preset?.questionCount ?? ExamPresetEditorPage.defaultQuestionCount}',
    );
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
    _questionCountController.dispose();
    super.dispose();
  }

  int? get _questionCount {
    final count = int.tryParse(_questionCountController.text.trim());
    return count != null &&
            count >= 1 &&
            count <= ExamPresetEditorPage.maxQuestionCount
        ? count
        : null;
  }

  ExamFeedback get _feedback => _immediateFeedback
      ? const ImmediateExamFeedback()
      : const EndOfExamFeedback();

  /// Whether every rule is the official exam's. The name may differ, and so
  /// may the definitions of terms: they help to study, not to score.
  bool get _isOfficial {
    final official = widget.officialExam;
    return _questionCount == official.questionCount &&
        _feedback == official.feedback &&
        _draw == official.draw &&
        _scoring == official.scoring;
  }

  /// Brings every rule back to the official exam's, keeping the name and the
  /// definitions of terms.
  void _resetToOfficial() {
    final official = widget.officialExam;
    setState(() {
      _questionCountController.text = '${official.questionCount}';
      _immediateFeedback = official.feedback is ImmediateExamFeedback;
      _draw = _draws.contains(official.draw)
          ? official.draw
          : const BalancedBySectionExamDraw();
      _scoring = switch (official.scoring) {
        final PointsExamScoring scoring => scoring,
      };
    });
  }

  Future<void> _editScoring(ExamScoringField field) {
    return ExamScoringSheet.show(
      context,
      scoring: _scoring,
      highlighted: field,
      onChanged: (scoring) => setState(() => _scoring = scoring),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preset = widget.preset;
    const sectionSpacing = SizedBox(height: AppSpacing.space28);
    // Only a bank with terms has definitions to hide (ADR 0010).
    final hasGlossary = context.select(
      (GlossaryTermsCubit cubit) => cubit.state.terms.isNotEmpty,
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
        footer: _SaveButton(onPressed: () => _save(context)),
        children: [
          AppTextField(
            key: ExamPresetEditorPage.nameFieldKey,
            label: Text(l10n.examPresetNameLabel),
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            hint: switch (_defaultName(l10n)) {
              final name? => Text(name),
              null => null,
            },
          ),
          const SizedBox(height: AppSpacing.space16),
          AppTextField(
            key: ExamPresetEditorPage.questionCountFieldKey,
            label: Text(l10n.examPresetQuestionCountLabel),
            controller: _questionCountController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            // The name's hint and the reset button follow the count as it is
            // typed.
            onChanged: (_) => setState(() {}),
            error: _questionCountChecked && _questionCount == null
                ? Text(
                    l10n.examPresetQuestionCountError(
                      ExamPresetEditorPage.maxQuestionCount,
                    ),
                  )
                : null,
          ),
          sectionSpacing,
          _FeedbackSection(
            immediateFeedback: _immediateFeedback,
            onChanged: (value) => setState(() => _immediateFeedback = value),
          ),
          if (hasGlossary) ...[
            sectionSpacing,
            _TermDefinitionsSection(
              termDefinitions: _termDefinitions,
              onChanged: (value) => setState(() => _termDefinitions = value),
            ),
          ],
          sectionSpacing,
          _ScoringSection(
            scoring: _scoring,
            onEdit: _editScoring,
            onResetToOfficial: _isOfficial ? null : _resetToOfficial,
          ),
          sectionSpacing,
          _DrawSection(
            draw: _draw,
            onChanged: (draw) => setState(() => _draw = draw),
          ),
        ],
      ),
    );
  }

  /// The name used when none is typed, such as "45 preguntas".
  String? _defaultName(AppLocalizations l10n) {
    final count = _questionCount;
    return count == null ? null : l10n.examQuestionCount(count);
  }

  Future<void> _save(BuildContext context) async {
    final count = _questionCount;
    if (count == null) {
      setState(() => _questionCountChecked = true);
      return;
    }
    final typedName = _nameController.text.trim();
    final saved = await context.read<ExamPresetEditorCubit>().save(
      name: typedName.isEmpty
          ? AppLocalizations.of(context).examQuestionCount(count)
          : typedName,
      questionCount: count,
      feedback: _feedback,
      scoring: _scoring,
      draw: _draw,
      termDefinitions: _termDefinitions,
    );
    if (saved != null && context.mounted) {
      AppNavigator.pop(context, saved);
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

/// The choices of «Qué preguntas salen», in the order of the control.
const _draws = [
  BalancedBySectionExamDraw(),
  UnansweredFirstExamDraw(),
  MistakesFirstExamDraw(),
];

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

/// Whether each answer shows right away whether it was right.
class _FeedbackSection extends StatelessWidget {
  const _FeedbackSection({
    required this.immediateFeedback,
    required this.onChanged,
  });

  final bool immediateFeedback;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(child: Text(l10n.examSettingsFeedbackTitle)),
        AppListRow(
          key: ExamPresetEditorPage.feedbackSwitchKey,
          title: Text(l10n.examPresetImmediateFeedbackTitle),
          subtitle: Text(l10n.examPresetImmediateFeedbackSubtitle),
          trailing: AppSwitch(value: immediateFeedback, onChanged: onChanged),
          onTap: () => onChanged(!immediateFeedback),
          showsChevron: false,
        ),
      ],
    );
  }
}

/// Whether prompts link their terms to their definitions.
class _TermDefinitionsSection extends StatelessWidget {
  const _TermDefinitionsSection({
    required this.termDefinitions,
    required this.onChanged,
  });

  final ExamTermDefinitions termDefinitions;
  final ValueChanged<ExamTermDefinitions> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = switch (termDefinitions) {
      AvailableExamTermDefinitions() => true,
      HiddenExamTermDefinitions() => false,
    };
    void toggle(bool value) => onChanged(
      value
          ? const AvailableExamTermDefinitions()
          : const HiddenExamTermDefinitions(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(child: Text(l10n.examSettingsTermDefinitionsTitle)),
        AppListRow(
          key: ExamPresetEditorPage.termDefinitionsSwitchKey,
          title: Text(l10n.examPresetTermDefinitionsTitle),
          subtitle: Text(l10n.examPresetTermDefinitionsSubtitle),
          trailing: AppSwitch(value: available, onChanged: toggle),
          onTap: () => toggle(!available),
          showsChevron: false,
        ),
      ],
    );
  }
}

/// The points of each kind of answer, and a button that brings back the
/// official exam's rules.
class _ScoringSection extends StatelessWidget {
  const _ScoringSection({
    required this.scoring,
    required this.onEdit,
    required this.onResetToOfficial,
  });

  final PointsExamScoring scoring;
  final ValueChanged<ExamScoringField> onEdit;

  /// Null when every rule is already the official exam's.
  final VoidCallback? onResetToOfficial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _SectionLabel(child: Text(l10n.examSettingsScoringTitle)),
            ),
            TextButton(
              key: ExamPresetEditorPage.resetButtonKey,
              onPressed: onResetToOfficial,
              child: Text(l10n.examPresetResetToOfficial),
            ),
          ],
        ),
        _ScoringFields(scoring: scoring, onTap: onEdit),
      ],
    );
  }
}

/// «Qué preguntas salen»: a control with the [_draws], and a description of
/// the chosen one.
class _DrawSection extends StatelessWidget {
  const _DrawSection({required this.draw, required this.onChanged});

  final ExamDraw draw;
  final ValueChanged<ExamDraw> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = context.watch<ExamDrawCountsCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(child: Text(l10n.examSettingsDrawTitle)),
        const SizedBox(height: AppSpacing.space8),
        AppSegmentedControl(
          key: ExamPresetEditorPage.drawControlKey,
          segments: [
            for (final draw in _draws) _DrawSegment(draw: draw, counts: counts),
          ],
          selectedIndex: _draws.indexOf(draw).clamp(0, 2),
          onChanged: (index) => onChanged(_draws[index]),
        ),
        const SizedBox(height: AppSpacing.space8),
        _Caption(
          child: Text(switch (draw) {
            BalancedBySectionExamDraw() =>
              l10n.examPresetDrawBalancedDescription,
            UnansweredFirstExamDraw() =>
              l10n.examPresetDrawUnansweredFirstDescription,
            MistakesFirstExamDraw() =>
              l10n.examPresetDrawMistakesFirstDescription,
          }),
        ),
      ],
    );
  }
}

/// The label of a group of settings, as a list section labels its rows.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: DefaultTextStyle.merge(
        style: AppListSectionStyle.of(context).labelTextStyle,
        child: child,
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

/// The points of each kind of answer, each in a box that opens the sheet to
/// change them.
class _ScoringFields extends StatelessWidget {
  const _ScoringFields({required this.scoring, required this.onTap});

  final PointsExamScoring scoring;
  final ValueChanged<ExamScoringField> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space8 + 2,
      children: [
        for (final field in ExamScoringField.values)
          Expanded(
            child: AppFieldButton(
              key: ExamPresetEditorPage.pointsKey(field),
              label: Text(field.label(l10n)),
              value: ExamScoringPointsText(points: field.pointsOf(scoring)),
              onTap: () => onTap(field),
            ),
          ),
      ],
    );
  }
}

/// A choice of «Qué preguntas salen», with how many of the bank's questions
/// it favors below. While they are counted, an empty line keeps the control
/// from jumping; when counting fails, no count shows.
class _DrawSegment extends StatelessWidget {
  const _DrawSegment({required this.draw, required this.counts});

  final ExamDraw draw;
  final AsyncState<ExamDrawCounts> counts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final count = counts.valueOrNull?.of(draw);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(switch (draw) {
          BalancedBySectionExamDraw() => l10n.examSettingsDrawBalanced,
          UnansweredFirstExamDraw() => l10n.examSettingsDrawUnansweredFirst,
          MistakesFirstExamDraw() => l10n.examSettingsDrawMistakesFirst,
        }),
        if (count != null || counts is AsyncLoading)
          Text(
            count == null ? ' ' : l10n.examQuestionCount(count),
            style: theme.typography.label.copyWith(
              fontWeight: FontWeight.w400,
              color: theme.colors.onSurfaceMuted,
            ),
          ),
      ],
    );
  }
}
