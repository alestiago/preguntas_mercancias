import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/app_navigator.dart';
import 'cubit/exam_preset_editor_cubit.dart';

/// Creates a simulacro preset, or edits or deletes [preset].
///
/// The same page opens from the settings and from the simulacro setup (ADR
/// 0008). It pops with the saved preset, or with null when the preset was
/// deleted or nothing was saved.
class ExamPresetEditorPage extends StatelessWidget {
  const ExamPresetEditorPage({super.key, this.preset});

  /// The preset to edit, or null to create one.
  final ExamPreset? preset;

  /// The most questions a preset may ask for. A simulacro has fewer when the
  /// bank or the search has fewer.
  static const maxQuestionCount = 999;

  /// Opens the editor and returns the preset it saved, if any.
  static Future<ExamPreset?> open(BuildContext context, {ExamPreset? preset}) {
    return AppNavigator.push<ExamPreset>(
      context,
      ExamPresetEditorPage(preset: preset),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExamPresetEditorCubit(
        examPresetStore: context.read<ExamPresetStore>(),
        preset: preset,
      ),
      child: _ExamPresetEditorView(preset: preset),
    );
  }
}

class _ExamPresetEditorView extends StatefulWidget {
  const _ExamPresetEditorView({required this.preset});

  final ExamPreset? preset;

  @override
  State<_ExamPresetEditorView> createState() => _ExamPresetEditorViewState();
}

class _ExamPresetEditorViewState extends State<_ExamPresetEditorView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _questionCountController;
  late bool _immediateFeedback;

  @override
  void initState() {
    super.initState();
    final preset = widget.preset;
    _nameController = TextEditingController(text: preset?.name ?? '');
    _questionCountController = TextEditingController(
      text: '${preset?.questionCount ?? 30}',
    );
    _immediateFeedback = preset?.feedback is ImmediateExamFeedback;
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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final preset = widget.preset;

    return BlocConsumer<ExamPresetEditorCubit, ExamPresetEditorState>(
      listener: (context, state) {
        switch (state.status) {
          case ExamPresetEditorStatus.saved:
            AppNavigator.pop(context, state.savedPreset);
          case ExamPresetEditorStatus.deleted:
            AppNavigator.pop(context);
          case ExamPresetEditorStatus.failure:
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localizations.examPresetsWriteFailure)),
            );
          case ExamPresetEditorStatus.editing || ExamPresetEditorStatus.saving:
            break;
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppTopBar(
          title: Text(
            preset == null
                ? localizations.examPresetsNew
                : localizations.examPresetEditorEditTitle,
          ),
          actions: [
            if (preset != null)
              IconButton(
                key: const ValueKey('exam-preset-delete-button'),
                tooltip: localizations.examPresetDelete,
                onPressed: state.isBusy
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
                        labelText: localizations.examPresetNameLabel,
                        hintText: _defaultName(localizations),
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
                      labelText: localizations.examPresetQuestionCountLabel,
                    ),
                    validator: (_) => _questionCount == null
                        ? localizations.examPresetQuestionCountError(
                            ExamPresetEditorPage.maxQuestionCount,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  AppListRow(
                    key: const ValueKey('exam-preset-feedback-switch'),
                    title: Text(localizations.examPresetImmediateFeedbackTitle),
                    subtitle: Text(
                      localizations.examPresetImmediateFeedbackSubtitle,
                    ),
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
                  const SizedBox(height: AppSpacing.space28),
                  AppButton(
                    key: const ValueKey('exam-preset-save-button'),
                    onPressed: state.isBusy ? null : () => _save(context),
                    child: Text(localizations.examPresetSave),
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
  String? _defaultName(AppLocalizations localizations) {
    final count = _questionCount;
    return count == null ? null : localizations.examQuestionCount(count);
  }

  void _save(BuildContext context) {
    final count = _questionCount;
    if (!_formKey.currentState!.validate() || count == null) {
      return;
    }
    final typedName = _nameController.text.trim();
    context.read<ExamPresetEditorCubit>().save(
      name: typedName.isEmpty
          ? AppLocalizations.of(context).examQuestionCount(count)
          : typedName,
      questionCount: count,
      feedback: _immediateFeedback
          ? const ImmediateExamFeedback()
          : const EndOfExamFeedback(),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ExamPreset preset) async {
    final localizations = AppLocalizations.of(context);
    final cubit = context.read<ExamPresetEditorCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(localizations.examPresetDeleteConfirmationTitle(preset.name)),
      content: Text(localizations.examPresetDeleteConfirmationMessage),
      cancelLabel: Text(localizations.cancel),
      confirmLabel: Text(
        localizations.examPresetDeleteConfirm,
        key: const ValueKey('confirm-delete-exam-preset-button'),
      ),
    );
    if (confirmed) {
      await cubit.delete();
    }
  }
}
