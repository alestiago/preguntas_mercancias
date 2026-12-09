import 'package:flutter/widgets.dart';
import 'package:quiz_app/quiz_app.dart';

import '../l10n/app_localizations.dart';

/// The study tips of Preguntas SCS Enfermería: tricks that hold in its bank, myths it disproves and facts about its content.
///
/// Each one rests on the bank's analysis report
/// (`packages/questions_bank/scs_enfermero_questions_bank/analysis/enfermero_231130/report.md`), which its
/// evidence quotes. Keep the figures in step when the bank changes.
List<StudyTip> scsStudyTips(BuildContext context) {
  final l10n = ScsLocalizations.of(context);
  return [
    StudyTip(
      id: 'read_the_ending',
      kind: StudyTipKind.trick,
      title: l10n.studyTipReadTheEndingTitle,
      body: l10n.studyTipReadTheEndingBody,
      evidence: l10n.studyTipReadTheEndingEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'all_correct_option',
      kind: StudyTipKind.trick,
      title: l10n.studyTipAllCorrectOptionTitle,
      body: l10n.studyTipAllCorrectOptionBody,
      evidence: l10n.studyTipAllCorrectOptionEvidence,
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
      id: 'shortest_answer',
      kind: StudyTipKind.trick,
      title: l10n.studyTipShortestAnswerTitle,
      body: l10n.studyTipShortestAnswerBody,
      evidence: l10n.studyTipShortestAnswerEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'frequent_topics',
      kind: StudyTipKind.fact,
      title: l10n.studyTipFrequentTopicsTitle,
      body: l10n.studyTipFrequentTopicsBody,
      evidence: l10n.studyTipFrequentTopicsEvidence,
      illustration: _placeholder,
    ),
    StudyTip(
      id: 'nursing_models',
      kind: StudyTipKind.fact,
      title: l10n.studyTipNursingModelsTitle,
      body: l10n.studyTipNursingModelsBody,
      evidence: l10n.studyTipNursingModelsEvidence,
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
      id: 'absolute_words',
      kind: StudyTipKind.myth,
      title: l10n.studyTipAbsoluteWordsTitle,
      body: l10n.studyTipAbsoluteWordsBody,
      evidence: l10n.studyTipAbsoluteWordsEvidence,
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
  ];
}

// TODO(product): an illustration for each tip.
const _placeholder = Placeholder();
