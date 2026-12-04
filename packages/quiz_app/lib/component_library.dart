/// Public surface used by the repository's Widgetbook component catalog.
library;

export 'l10n/app_localizations.dart' show AppLocalizations;
export 'src/history/answer_history.dart'
    show AnswerHistoryEntry, AnswerHistorySection;
export 'src/history/widgets/answer_history_date_header.dart'
    show AnswerHistoryDateHeader;
export 'src/history/widgets/answer_history_list.dart' show AnswerHistoryList;
export 'src/home/bloc/home_bloc.dart' show HomeData;
export 'src/home/widgets/home_progress_summary.dart' show HomeProgressSummary;
export 'src/onboarding/onboarding_content.dart'
    show OnboardingContent, OnboardingStep;
export 'src/onboarding/view/onboarding_view.dart' show OnboardingView;
export 'src/practice/bloc/practice_bloc.dart' show PracticePrimaryAction;
export 'src/practice/session/practice_question_policy.dart'
    show SessionQuestionStatus;
export 'src/practice/session/question_answer_presentation.dart'
    show QuestionAnswerPresentation;
export 'src/practice/widgets/answer_feedback.dart'
    show AnswerReferenceNote, AnswerVerdictBanner;
export 'src/practice/widgets/exit_practice_button.dart'
    show ExitPracticeIconButton, SimulacroExitChoice, showExitSimulacroDialog;
export 'src/practice/widgets/practice_progress_divider.dart'
    show PracticeProgressDivider;
export 'src/practice/widgets/practice_question_header.dart'
    show PracticeQuestionHeader;
export 'src/practice/widgets/practice_question_panel.dart'
    show PracticeQuestionPanel;
export 'src/practice/widgets/practice_section_selector.dart'
    show PracticeSectionSelector;
export 'src/practice/widgets/practice_session_footer.dart'
    show PracticeSessionFooter;
export 'src/practice/widgets/session_question_status_badge.dart'
    show SessionQuestionStatusBadge;
