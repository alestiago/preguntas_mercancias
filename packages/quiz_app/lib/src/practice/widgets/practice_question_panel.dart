import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../glossary/widgets/question_prompt.dart';
import '../session/question_answer_presentation.dart';

class PracticeQuestionPanel extends StatelessWidget {
  /// Finds the answer [option] in tests, wherever shuffling put it.
  static ValueKey<String> answerKey(QuestionOption option) =>
      ValueKey('answer-${option.code}');

  const PracticeQuestionPanel({
    super.key,
    required this.question,
    required this.answerPresentation,
    required this.selectedOption,
    required this.onAnswer,
    this.showsResult = true,
    this.glossary = Glossary.empty,
  });

  final Question question;
  final QuestionAnswerPresentation answerPresentation;
  final QuestionOption? selectedOption;
  final ValueChanged<QuestionOption> onAnswer;

  /// Whether an answered question shows which option was correct. When it
  /// doesn't, only the chosen option is marked.
  final bool showsResult;

  /// The terms that the prompt links to.
  final Glossary glossary;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionPrompt(
          question: question,
          glossary: glossary,
          style: theme.typography.heading.copyWith(
            color: theme.colors.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.space20),
        for (final answer in answerPresentation.answers) ...[
          _AnswerOption(
            answer: answer,
            displayOption: answerPresentation.displayOptionFor(answer.option),
            correctOption: question.correctOption,
            selectedOption: selectedOption,
            showsResult: showsResult,
            onPressed: () => onAnswer(answer.option),
          ),
          const SizedBox(height: AppSpacing.space8 + 2),
        ],
      ],
    );
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.answer,
    required this.displayOption,
    required this.correctOption,
    required this.selectedOption,
    required this.showsResult,
    required this.onPressed,
  });

  final QuestionAnswer answer;
  final QuestionOption displayOption;
  final QuestionOption correctOption;
  final QuestionOption? selectedOption;
  final bool showsResult;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final answered = selectedOption != null;
    final selected = selectedOption == answer.option;
    final correct = correctOption == answer.option;
    final revealed = answered && showsResult;
    final l10n = AppLocalizations.of(context);
    final state = switch ((revealed, selected, correct)) {
      (true, _, true) => AppChoiceState.correct,
      (true, true, false) => AppChoiceState.incorrect,
      (_, true, _) => AppChoiceState.selected,
      _ => AppChoiceState.idle,
    };

    final semanticsParts = [
      l10n.answerOptionSemantics(displayOption.code, answer.text),
      if (selected) l10n.selectedAnswerSemantics,
      if (revealed && correct) l10n.correctAnswerFeedbackTitle,
      if (revealed && selected && !correct) l10n.incorrectAnswerFeedbackTitle,
    ];

    return Semantics(
      button: true,
      enabled: !answered,
      selected: selected,
      label: semanticsParts.join('. '),
      excludeSemantics: true,
      onTap: answered ? null : onPressed,
      child: AppChoiceTile(
        key: PracticeQuestionPanel.answerKey(answer.option),
        marker: Text(displayOption.code),
        state: state,
        onTap: answered ? null : onPressed,
        trailing: switch (state) {
          AppChoiceState.correct => const Icon(Icons.check),
          AppChoiceState.incorrect => const Icon(Icons.close),
          _ => null,
        },
        child: Text(answer.text),
      ),
    );
  }
}
