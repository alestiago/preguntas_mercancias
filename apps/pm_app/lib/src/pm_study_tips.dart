import 'package:flutter/widgets.dart';
import 'package:quiz_app/quiz_app.dart';

import '../l10n/app_localizations.dart';

/// The study tips of Preguntas Mercancías: tricks that hold in its bank, myths it disproves and facts about its content.
///
/// Each one rests on the bank's analysis report
/// (`packages/questions_bank/transporte_mercancias_questions_bank/analysis/pm_260326/report.md`), which its
/// evidence quotes. Keep the figures in step when the bank changes.
List<StudyTip> pmStudyTips(BuildContext context) {
  final l10n = PmLocalizations.of(context);
  return [
    StudyTip(
      id: 'all_correct_option',
      kind: StudyTipKind.trick,
      title: l10n.studyTipAllCorrectOptionTitle,
      body: l10n.studyTipAllCorrectOptionBody,
      evidence: l10n.studyTipAllCorrectOptionEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'none_correct_option',
      kind: StudyTipKind.trick,
      title: l10n.studyTipNoneCorrectOptionTitle,
      body: l10n.studyTipNoneCorrectOptionBody,
      evidence: l10n.studyTipNoneCorrectOptionEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'combined_option',
      kind: StudyTipKind.trick,
      title: l10n.studyTipCombinedOptionTitle,
      body: l10n.studyTipCombinedOptionBody,
      evidence: l10n.studyTipCombinedOptionEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'absolute_words',
      kind: StudyTipKind.trick,
      title: l10n.studyTipAbsoluteWordsTitle,
      body: l10n.studyTipAbsoluteWordsBody,
      evidence: l10n.studyTipAbsoluteWordsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'longest_answer',
      kind: StudyTipKind.trick,
      title: l10n.studyTipLongestAnswerTitle,
      body: l10n.studyTipLongestAnswerBody,
      evidence: l10n.studyTipLongestAnswerEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'recurring_options',
      kind: StudyTipKind.trick,
      title: l10n.studyTipRecurringOptionsTitle,
      body: l10n.studyTipRecurringOptionsBody,
      evidence: l10n.studyTipRecurringOptionsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'trap_figures',
      kind: StudyTipKind.trick,
      title: l10n.studyTipTrapFiguresTitle,
      body: l10n.studyTipTrapFiguresBody,
      evidence: l10n.studyTipTrapFiguresEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'twin_questions',
      kind: StudyTipKind.trick,
      title: l10n.studyTipTwinQuestionsTitle,
      body: l10n.studyTipTwinQuestionsBody,
      evidence: l10n.studyTipTwinQuestionsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'key_figures',
      kind: StudyTipKind.fact,
      title: l10n.studyTipKeyFiguresTitle,
      body: l10n.studyTipKeyFiguresBody,
      evidence: l10n.studyTipKeyFiguresEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'key_laws',
      kind: StudyTipKind.fact,
      title: l10n.studyTipKeyLawsTitle,
      body: l10n.studyTipKeyLawsBody,
      evidence: l10n.studyTipKeyLawsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'biggest_section',
      kind: StudyTipKind.fact,
      title: l10n.studyTipBiggestSectionTitle,
      body: l10n.studyTipBiggestSectionBody,
      evidence: l10n.studyTipBiggestSectionEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'middle_values',
      kind: StudyTipKind.myth,
      title: l10n.studyTipMiddleValuesTitle,
      body: l10n.studyTipMiddleValuesBody,
      evidence: l10n.studyTipMiddleValuesEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'shortest_answer',
      kind: StudyTipKind.myth,
      title: l10n.studyTipShortestAnswerTitle,
      body: l10n.studyTipShortestAnswerBody,
      evidence: l10n.studyTipShortestAnswerEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'hedge_words',
      kind: StudyTipKind.myth,
      title: l10n.studyTipHedgeWordsTitle,
      body: l10n.studyTipHedgeWordsBody,
      evidence: l10n.studyTipHedgeWordsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'similar_options',
      kind: StudyTipKind.myth,
      title: l10n.studyTipSimilarOptionsTitle,
      body: l10n.studyTipSimilarOptionsBody,
      evidence: l10n.studyTipSimilarOptionsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'answer_letter',
      kind: StudyTipKind.myth,
      title: l10n.studyTipAnswerLetterTitle,
      body: l10n.studyTipAnswerLetterBody,
      evidence: l10n.studyTipAnswerLetterEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'prompt_words',
      kind: StudyTipKind.myth,
      title: l10n.studyTipPromptWordsTitle,
      body: l10n.studyTipPromptWordsBody,
      evidence: l10n.studyTipPromptWordsEvidence,
      illustration: _placeholder,
    ),
  ];
}

// TODO(product): an illustration for each tip.
const _placeholder = Placeholder();
