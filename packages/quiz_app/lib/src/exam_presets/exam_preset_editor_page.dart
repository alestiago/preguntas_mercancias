import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../navigation/app_navigator.dart';
import '../shared/state/action_cubit.dart';
import 'cubit/exam_preset_editor_cubit.dart';
import '../navigation/app_page.dart';
import 'widgets/exam_scoring_sheet.dart';

/// Creates a simulacro preset, or edits or deletes [preset].
///
/// The same page opens from the settings and from the simulacro setup (ADR
/// 0008). It pops with the saved preset, or with null when the preset was
/// deleted or nothing was saved.
class ExamPresetEditorPage extends StatelessWidget implements AppPage {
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
    return BlocProvider(
      create: (context) => ExamPresetEditorCubit(
        examPresetStore: context.read<ExamPresetStore>(),
        preset: preset,
      ),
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
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _questionCountController;
  late bool _immediateFeedback;
  late ExamDraw _draw;
  late PointsExamScoring _scoring;

  /// The choices of «Qué preguntas salen», in the order of the control.
  static const _draws = [
    BalancedBySectionExamDraw(),
    UnansweredFirstExamDraw(),
    MistakesFirstExamDraw(),
  ];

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

  /// Whether every rule is the official exam's. The name may differ.
  bool get _isOfficial {
    final official = widget.officialExam;
    return _questionCount == official.questionCount &&
        _feedback == official.feedback &&
        _draw == official.draw &&
        _scoring == official.scoring;
  }

  /// Brings every rule back to the official exam's, keeping the name.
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

    return BlocConsumer<ExamPresetEditorCubit, ActionStatus>(
      listenWhen: (_, status) => status == ActionStatus.failure,
      listener: (context, _) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.examPresetsWriteFailure))),
      builder: (context, status) => Scaffold(
        appBar: AppTopBar(
          title: Text(
            preset == null
                ? l10n.examPresetsNew
                : l10n.examPresetEditorEditTitle,
          ),
          actions: [
            if (preset != null)
              IconButton(
                key: const ValueKey('exam-preset-delete-button'),
                tooltip: l10n.examPresetDelete,
                onPressed: status == ActionStatus.inProgress
                    ? null
                    : () => _confirmDelete(context, preset),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: AppContentFrame(
              child: ListView(
                padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
                children: [
                  ListenableBuilder(
                    listenable: _questionCountController,
                    builder: (context, _) => TextFormField(
                      key: const ValueKey('exam-preset-name-field'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.examPresetNameLabel,
                        hintText: _defaultName(l10n),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space20),
                  TextFormField(
                    key: const ValueKey('exam-preset-question-count-field'),
                    controller: _questionCountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: l10n.examPresetQuestionCountLabel,
                    ),
                    // The reset button follows the count as it is typed.
                    onChanged: (_) => setState(() {}),
                    validator: (_) => _questionCount == null
                        ? l10n.examPresetQuestionCountError(
                            ExamPresetEditorPage.maxQuestionCount,
                          )
                        : null,
                  ),
                  sectionSpacing,
                  _SectionLabel(child: Text(l10n.examSettingsFeedbackTitle)),
                  AppListRow(
                    key: const ValueKey('exam-preset-feedback-switch'),
                    title: Text(l10n.examPresetImmediateFeedbackTitle),
                    subtitle: Text(l10n.examPresetImmediateFeedbackSubtitle),
                    trailing: AppSwitch(
                      value: _immediateFeedback,
                      onChanged: (value) =>
                          setState(() => _immediateFeedback = value),
                    ),
                    onTap: () => setState(
                      () => _immediateFeedback = !_immediateFeedback,
                    ),
                    showsChevron: false,
                  ),
                  sectionSpacing,
                  _SectionLabel(child: Text(l10n.examSettingsDrawTitle)),
                  const SizedBox(height: AppSpacing.space8),
                  AppSegmentedControl(
                    key: const ValueKey('exam-preset-draw-control'),
                    segments: [
                      Text(l10n.examSettingsDrawBalanced),
                      Text(l10n.examSettingsDrawUnansweredFirst),
                      Text(l10n.examSettingsDrawMistakesFirst),
                    ],
                    selectedIndex: _draws.indexOf(_draw).clamp(0, 2),
                    onChanged: (index) => setState(() => _draw = _draws[index]),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  _Caption(
                    child: Text(switch (_draw) {
                      BalancedBySectionExamDraw() =>
                        l10n.examPresetDrawBalancedDescription,
                      UnansweredFirstExamDraw() =>
                        l10n.examPresetDrawUnansweredFirstDescription,
                      MistakesFirstExamDraw() =>
                        l10n.examPresetDrawMistakesFirstDescription,
                    }),
                  ),
                  sectionSpacing,
                  Row(
                    children: [
                      Expanded(
                        child: _SectionLabel(
                          child: Text(l10n.examSettingsScoringTitle),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('exam-preset-reset-button'),
                        onPressed: _isOfficial ? null : _resetToOfficial,
                        child: Text(l10n.examPresetResetToOfficial),
                      ),
                    ],
                  ),
                  _ScoringFields(scoring: _scoring, onTap: _editScoring),
                  sectionSpacing,
                  AppButton(
                    key: const ValueKey('exam-preset-save-button'),
                    onPressed: status == ActionStatus.inProgress
                        ? null
                        : () => _save(context),
                    child: Text(l10n.examPresetSave),
                  ),
                ],
              ),
            ),
          ),
        ),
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
    if (!_formKey.currentState!.validate() || count == null) {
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
        key: const ValueKey('confirm-delete-exam-preset-button'),
      ),
    );
    if (confirmed && await cubit.delete() && context.mounted) {
      AppNavigator.pop(context);
    }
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
              key: ValueKey('exam-preset-${field.name}-points'),
              label: Text(field.label(l10n)),
              value: ExamScoringPointsText(points: field.pointsOf(scoring)),
              onTap: () => onTap(field),
            ),
          ),
      ],
    );
  }
}
