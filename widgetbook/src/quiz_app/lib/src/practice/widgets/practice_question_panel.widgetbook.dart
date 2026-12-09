import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';
import '../../../../../fixtures/widgetbook_fixtures.dart';
import '../../../../../support/use_case_frame.dart';

final practiceQuestionPanelComponent = WidgetbookComponent(
  name: 'PracticeQuestionPanel',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final shuffled = context.knobs.boolean(
          label: 'Shuffle answers',
          initialValue: false,
        );
        final selectedOption = context.knobs.objectOrNull.dropdown(
          label: 'Selected option',
          options: QuestionOption.values,
          labelBuilder: (option) => option.code,
        );

        return _InteractiveQuestionPanel(
          key: ValueKey('$shuffled-$selectedOption'),
          shuffled: shuffled,
          initialSelectedOption: selectedOption,
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Long content',
      builder: (_) => const _InteractiveQuestionPanel(longContent: true),
    ),
    WidgetbookUseCase(
      name: 'Glossary term',
      builder: (_) => const _InteractiveQuestionPanel(glossaryTerm: true),
    ),
  ],
);

class _InteractiveQuestionPanel extends StatefulWidget {
  const _InteractiveQuestionPanel({
    super.key,
    this.shuffled = false,
    this.initialSelectedOption,
    this.longContent = false,
    this.glossaryTerm = false,
  });

  final bool shuffled;
  final QuestionOption? initialSelectedOption;
  final bool longContent;

  /// Whether the prompt has a glossary term that opens its definition.
  final bool glossaryTerm;

  @override
  State<_InteractiveQuestionPanel> createState() =>
      _InteractiveQuestionPanelState();
}

class _InteractiveQuestionPanelState extends State<_InteractiveQuestionPanel> {
  late QuestionOption? _selectedOption = widget.initialSelectedOption;

  @override
  Widget build(BuildContext context) {
    final question = widget.glossaryTerm
        ? WidgetbookFixtures.questionWithGlossaryTerm()
        : widget.longContent
        ? WidgetbookFixtures.longQuestion()
        : WidgetbookFixtures.question();
    final presentation = WidgetbookFixtures.presentation(
      question,
      shuffled: widget.shuffled,
    );

    return UseCaseFrame(
      builder: (context) => PracticeQuestionPanel(
        question: question,
        answerPresentation: presentation,
        selectedOption: _selectedOption,
        glossary: widget.glossaryTerm
            ? WidgetbookFixtures.glossary
            : Glossary.empty,
        onAnswer: (option) {
          setState(() => _selectedOption = option);
          showCallbackNotification(
            context,
            'onAnswer',
            'option ${option.code}',
          );
        },
      ),
    );
  }
}
