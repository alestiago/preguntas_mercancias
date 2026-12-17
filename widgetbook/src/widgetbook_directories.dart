// The mirror contains literal `<package>/lib/src` subtrees inside
// this application's `src` directory. Those files are not package libraries.
// ignore_for_file: avoid_relative_lib_imports

import 'pm_app/lib/src/pm_study_tips.widgetbook.dart';
import 'quiz_app/lib/src/history/exam_result_settings_page.widgetbook.dart';
import 'quiz_app/lib/src/history/widgets/answer_history_date_header.widgetbook.dart';
import 'quiz_app/lib/src/history/widgets/answer_history_list.widgetbook.dart';
import 'quiz_app/lib/src/home/widgets/home_progress_summary.widgetbook.dart';
import 'quiz_app/lib/src/onboarding/view/onboarding_view.widgetbook.dart';
import 'quiz_app/lib/src/practice/summary/widgets/exam_score_header.widgetbook.dart';
import 'quiz_app/lib/src/practice/summary/widgets/practice_summary_question_tile.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/answer_feedback.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/exam_penalty_notice.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/exit_practice_icon_button.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_progress_divider.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_question_header.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_question_panel.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_section_selector.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_session_footer.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/session_question_status_badge.widgetbook.dart';
import 'quiz_app/lib/src/premium/view/premium_sheet_view.widgetbook.dart';
import 'quiz_app/lib/src/premium/view/premium_welcome_view.widgetbook.dart';
import 'quiz_app/lib/src/premium/widgets/premium_badge.widgetbook.dart';
import 'quiz_app/lib/src/settings/account_view.widgetbook.dart';
import 'quiz_app/lib/src/settings/settings_page.widgetbook.dart';
import 'quiz_app/lib/src/tips/view/study_tip_view.widgetbook.dart';
import 'scs_preguntas/lib/src/scs_study_tips.widgetbook.dart';
import 'support/directory_tree.dart';
import 'ui_kit/lib/src/banner/app_banner.widgetbook.dart';
import 'ui_kit/lib/src/button/app_button.widgetbook.dart';
import 'ui_kit/lib/src/check_list/app_check_list.widgetbook.dart';
import 'ui_kit/lib/src/choice_tile/app_choice_tile.widgetbook.dart';
import 'ui_kit/lib/src/confirm_dialog/app_confirm_dialog.widgetbook.dart';
import 'ui_kit/lib/src/content_frame/app_content_frame.widgetbook.dart';
import 'ui_kit/lib/src/continue_with_email_button/app_continue_with_email_button.widgetbook.dart';
import 'ui_kit/lib/src/continue_with_google_button/app_continue_with_google_button.widgetbook.dart';
import 'ui_kit/lib/src/empty_slot/app_empty_slot.widgetbook.dart';
import 'ui_kit/lib/src/field_button/app_field_button.widgetbook.dart';
import 'ui_kit/lib/src/list_row/app_list_row.widgetbook.dart';
import 'ui_kit/lib/src/list_section/app_list_section.widgetbook.dart';
import 'ui_kit/lib/src/loading_indicator/app_loading_indicator.widgetbook.dart';
import 'ui_kit/lib/src/annotated_text/app_annotated_text.widgetbook.dart';
import 'ui_kit/lib/src/message_panel/app_message_panel.widgetbook.dart';
import 'ui_kit/lib/src/number_stepper/app_number_stepper.widgetbook.dart';
import 'ui_kit/lib/src/outcome_layout/app_outcome_layout.widgetbook.dart';
import 'ui_kit/lib/src/page_header/app_page_header.widgetbook.dart';
import 'ui_kit/lib/src/pill/app_pill.widgetbook.dart';
import 'ui_kit/lib/src/progress_bar/app_progress_bar.widgetbook.dart';
import 'ui_kit/lib/src/radio_mark/app_radio_mark.widgetbook.dart';
import 'ui_kit/lib/src/search_layout/app_search_layout.widgetbook.dart';
import 'ui_kit/lib/src/segmented_control/app_segmented_control.widgetbook.dart';
import 'ui_kit/lib/src/sheet/app_sheet.widgetbook.dart';
import 'ui_kit/lib/src/slot_meter/app_slot_meter.widgetbook.dart';
import 'ui_kit/lib/src/stat/app_stat.widgetbook.dart';
import 'ui_kit/lib/src/status_badge/app_status_badge.widgetbook.dart';
import 'ui_kit/lib/src/step_indicator/app_step_indicator.widgetbook.dart';
import 'ui_kit/lib/src/step_list/app_step_list.widgetbook.dart';
import 'ui_kit/lib/src/step_marker/app_step_marker.widgetbook.dart';
import 'ui_kit/lib/src/surface/app_surface.widgetbook.dart';
import 'ui_kit/lib/src/switch/app_switch.widgetbook.dart';
import 'ui_kit/lib/src/table/app_table.widgetbook.dart';
import 'ui_kit/lib/src/text_field/app_text_field.widgetbook.dart';
import 'ui_kit/lib/src/top_bar/app_top_bar.widgetbook.dart';

/// Every story, by the folder of the source file it shows.
final widgetbookDirectories = directoryTree({
  'ui_kit/lib/src/banner': [appBannerComponent],
  'ui_kit/lib/src/button': [appButtonComponent],
  'ui_kit/lib/src/check_list': [appCheckListComponent],
  'ui_kit/lib/src/choice_tile': [appChoiceTileComponent],
  'ui_kit/lib/src/confirm_dialog': [appConfirmDialogComponent],
  'ui_kit/lib/src/content_frame': [appContentFrameComponent],
  'ui_kit/lib/src/continue_with_email_button': [
    appContinueWithEmailButtonComponent,
  ],
  'ui_kit/lib/src/continue_with_google_button': [
    appContinueWithGoogleButtonComponent,
  ],
  'ui_kit/lib/src/empty_slot': [appEmptySlotComponent],
  'ui_kit/lib/src/field_button': [appFieldButtonComponent],
  'ui_kit/lib/src/list_row': [appListRowComponent],
  'ui_kit/lib/src/list_section': [appListSectionComponent],
  'ui_kit/lib/src/loading_indicator': [appLoadingIndicatorComponent],
  'ui_kit/lib/src/annotated_text': [appAnnotatedTextComponent],
  'ui_kit/lib/src/message_panel': [appMessagePanelComponent],
  'ui_kit/lib/src/number_stepper': [appNumberStepperComponent],
  'ui_kit/lib/src/outcome_layout': [appOutcomeLayoutComponent],
  'ui_kit/lib/src/page_header': [appPageHeaderComponent],
  'ui_kit/lib/src/pill': [appPillComponent],
  'ui_kit/lib/src/progress_bar': [appProgressBarComponent],
  'ui_kit/lib/src/radio_mark': [appRadioMarkComponent],
  'ui_kit/lib/src/search_layout': [appSearchLayoutComponent],
  'ui_kit/lib/src/segmented_control': [appSegmentedControlComponent],
  'ui_kit/lib/src/sheet': [appSheetComponent],
  'ui_kit/lib/src/slot_meter': [appSlotMeterComponent],
  'ui_kit/lib/src/stat': [appStatComponent],
  'ui_kit/lib/src/status_badge': [appStatusBadgeComponent],
  'ui_kit/lib/src/step_indicator': [appStepIndicatorComponent],
  'ui_kit/lib/src/step_list': [appStepListComponent],
  'ui_kit/lib/src/step_marker': [appStepMarkerComponent],
  'ui_kit/lib/src/surface': [appSurfaceComponent],
  'ui_kit/lib/src/switch': [appSwitchComponent],
  'ui_kit/lib/src/table': [appTableComponent],
  'ui_kit/lib/src/text_field': [appTextFieldComponent],
  'ui_kit/lib/src/top_bar': [appTopBarComponent],
  'quiz_app/lib/src/home/widgets': [homeProgressSummaryComponent],
  'quiz_app/lib/src/onboarding/view': [onboardingViewComponent],
  'quiz_app/lib/src/settings': [accountViewComponent, settingsPageComponent],
  'quiz_app/lib/src/tips/view': [studyTipViewComponent],
  'pm_app/lib/src': [pmStudyTipsComponent],
  'scs_preguntas/lib/src': [scsStudyTipsComponent],
  'quiz_app/lib/src/history': [examResultSettingsPageComponent],
  'quiz_app/lib/src/history/widgets': [
    answerHistoryDateHeaderComponent,
    answerHistoryListComponent,
  ],
  'quiz_app/lib/src/practice/summary/widgets': [
    examScoreHeaderComponent,
    practiceSummaryQuestionTileComponent,
  ],
  'quiz_app/lib/src/practice/widgets': [
    answerReferenceNoteComponent,
    answerVerdictBannerComponent,
    examPenaltyNoticeComponent,
    exitPracticeIconButtonComponent,
    practiceProgressDividerComponent,
    practiceQuestionHeaderComponent,
    practiceQuestionPanelComponent,
    practiceSectionSelectorComponent,
    practiceSessionFooterComponent,
    sessionQuestionStatusBadgeComponent,
  ],
  'quiz_app/lib/src/premium/view': [
    premiumSheetViewComponent,
    premiumWelcomeViewComponent,
  ],
  'quiz_app/lib/src/premium/widgets': [premiumBadgeComponent],
});
