/// The widgets whose keys tests and `QuizAppRobot` find, such as
/// `PracticeSessionFooter.nextKey`. Only tests import this library; apps
/// import `quiz_app.dart`.
///
/// A widget declares the keys tests need as static members, next to where it
/// uses them, and is exported here with `show`.
library;

export 'src/practice/summary/practice_summary_page.dart'
    show PracticeSummaryPage, PracticeSummaryReturnDestination;
export 'src/practice/summary/widgets/exam_score_header.dart'
    show ExamScoreHeader;
export 'src/practice/view/practice_view.dart' show PracticeView;
export 'src/practice/widgets/answer_feedback.dart' show AnswerVerdictBanner;
export 'src/practice/widgets/exit_practice_icon_button.dart'
    show ExitPracticeIconButton;
export 'src/practice/widgets/practice_page_app_bar.dart'
    show PracticePageAppBar;
export 'src/practice/widgets/practice_question_header.dart'
    show PracticeQuestionHeader;
export 'src/practice/widgets/practice_question_panel.dart'
    show PracticeQuestionPanel;
export 'src/practice/widgets/practice_session_footer.dart'
    show PracticeSessionFooter;
export 'src/practice/widgets/question_navigation_drawer.dart'
    show QuestionNavigationDrawer;
