import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';
import '../../../../../support/fixture_factory.dart';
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

const _glossaryPrompt =
    'En los pacientes diagnosticados de EPOC con bajo riesgo de agudizaciones '
    'se recomienda vacunación: señale la opción INCORRECTA';

final _glossary = Glossary([
  GlossaryTerm(
    id: 'epoc',
    term: 'EPOC',
    definition:
        'Enfermedad pulmonar obstructiva crónica. Enfermedad del pulmón con '
        'síntomas respiratorios crónicos que obstruyen el flujo de aire de '
        'forma persistente. Su principal factor de riesgo es el tabaco.',
    source: 'GOLD, informe 2023',
    sourceUrl: Uri.parse('https://goldcopd.org'),
  ),
]);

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
    final fixture = WidgetbookFixtures.question(
      prompt: widget.glossaryTerm
          ? _glossaryPrompt
          : widget.longContent
          ? 'En un supuesto de transporte nacional con varias operaciones de carga, descarga y tránsito, ¿qué documentación debe conservar el conductor para acreditar el cumplimiento de todas las obligaciones aplicables durante el trayecto completo?'
          : null,
    );
    final question = widget.glossaryTerm
        ? _withTerm(fixture, 'epoc', 'EPOC')
        : fixture;
    final presentation = QuestionAnswerPresentation.forSession(
      question,
      shuffleAnswers: widget.shuffled,
      random: Random(7),
    );

    return UseCaseFrame(
      builder: (context) => PracticeQuestionPanel(
        question: question,
        answerPresentation: presentation,
        selectedOption: _selectedOption,
        glossary: widget.glossaryTerm ? _glossary : Glossary.empty,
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

/// [question] with [words] of its prompt linked to the term [termId].
Question _withTerm(Question question, String termId, String words) {
  final start = question.prompt.indexOf(words);
  return Question(
    code: question.code,
    section: question.section,
    prompt: question.prompt,
    answers: question.answers,
    correctOption: question.correctOption,
    promptTerms: [
      QuestionTerm(termId: termId, start: start, end: start + words.length),
    ],
  );
}
