import 'package:flutter/widgets.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import 'glossary_term_sheet.dart';

/// A question's prompt, whose glossary terms are underlined and open their
/// definition when tapped (ADR 0010).
///
/// Terms whose id [glossary] doesn't know show as plain text, so an empty
/// glossary shows the prompt as before.
class QuestionPrompt extends StatefulWidget {
  const QuestionPrompt({
    super.key,
    required this.question,
    this.glossary = Glossary.empty,
    this.style,
  });

  final Question question;
  final Glossary glossary;
  final TextStyle? style;

  @override
  State<QuestionPrompt> createState() => _QuestionPromptState();
}

class _QuestionPromptState extends State<QuestionPrompt> {
  /// The term whose definition is showing, so the prompt shows where it came
  /// from.
  String? _openTermId;

  Future<void> _open(GlossaryTerm term) async {
    setState(() => _openTermId = term.id);
    await GlossaryTermSheet.show(context, term);
    if (mounted) {
      setState(() => _openTermId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final prompt = widget.question.prompt;

    return AppAnnotatedText(
      text: prompt,
      style: AppAnnotatedTextStyle(textStyle: widget.style),
      annotations: [
        for (final questionTerm in widget.question.promptTerms)
          if (widget.glossary.termOf(questionTerm.termId) case final term?)
            AppTextAnnotation(
              range: TextRange(
                start: questionTerm.start,
                end: questionTerm.end,
              ),
              selected: term.id == _openTermId,
              semanticLabel: localizations.glossaryTermSemanticLabel(
                prompt.substring(questionTerm.start, questionTerm.end),
              ),
              onTap: () => _open(term),
            ),
      ],
    );
  }
}
