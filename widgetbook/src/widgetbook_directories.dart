// The mirror contains literal `<package>/lib/src` subtrees inside
// this application's `src` directory. Those files are not package libraries.
// ignore_for_file: avoid_relative_lib_imports

import 'package:widgetbook/widgetbook.dart';

import 'pm_app/lib/src/onboarding/onboarding_road.widgetbook.dart';
import 'quiz_app/lib/src/history/widgets/answer_history_date_header.widgetbook.dart';
import 'quiz_app/lib/src/history/widgets/answer_history_list.widgetbook.dart';
import 'quiz_app/lib/src/home/widgets/home_progress_summary.widgetbook.dart';
import 'quiz_app/lib/src/onboarding/view/onboarding_view.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/answer_feedback.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/exit_practice_button.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_progress_divider.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_question_header.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_question_panel.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_section_selector.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/practice_session_footer.widgetbook.dart';
import 'quiz_app/lib/src/practice/widgets/session_question_status_badge.widgetbook.dart';
import 'ui_kit/lib/src/banner/app_banner.widgetbook.dart';
import 'ui_kit/lib/src/confirm_dialog/app_confirm_dialog.widgetbook.dart';
import 'ui_kit/lib/src/content_frame/app_content_frame.widgetbook.dart';
import 'ui_kit/lib/src/loading_indicator/app_loading_indicator.widgetbook.dart';
import 'ui_kit/lib/src/message_panel/app_message_panel.widgetbook.dart';
import 'ui_kit/lib/src/pill/app_pill.widgetbook.dart';
import 'ui_kit/lib/src/status_badge/app_status_badge.widgetbook.dart';
import 'ui_kit/lib/src/surface/app_surface.widgetbook.dart';

final widgetbookDirectories = <WidgetbookNode>[
  WidgetbookCategory(
    name: 'ui_kit',
    children: [
      WidgetbookFolder(
        name: 'lib',
        children: [
          WidgetbookFolder(
            name: 'src',
            children: [
              WidgetbookFolder(name: 'banner', children: [appBannerComponent]),
              WidgetbookFolder(
                name: 'confirm_dialog',
                children: [appConfirmDialogComponent],
              ),
              WidgetbookFolder(
                name: 'content_frame',
                children: [appContentFrameComponent],
              ),
              WidgetbookFolder(
                name: 'loading_indicator',
                children: [appLoadingIndicatorComponent],
              ),
              WidgetbookFolder(
                name: 'message_panel',
                children: [appMessagePanelComponent],
              ),
              WidgetbookFolder(name: 'pill', children: [appPillComponent]),
              WidgetbookFolder(
                name: 'status_badge',
                children: [appStatusBadgeComponent],
              ),
              WidgetbookFolder(
                name: 'surface',
                children: [appSurfaceComponent],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  WidgetbookCategory(
    name: 'quiz_app',
    children: [
      WidgetbookFolder(
        name: 'lib',
        children: [
          WidgetbookFolder(
            name: 'src',
            children: [
              WidgetbookFolder(
                name: 'home',
                children: [
                  WidgetbookFolder(
                    name: 'widgets',
                    children: [homeProgressSummaryComponent],
                  ),
                ],
              ),
              WidgetbookFolder(
                name: 'onboarding',
                children: [
                  WidgetbookFolder(
                    name: 'view',
                    children: [onboardingViewComponent],
                  ),
                ],
              ),
              WidgetbookFolder(
                name: 'history',
                children: [
                  WidgetbookFolder(
                    name: 'widgets',
                    children: [
                      answerHistoryDateHeaderComponent,
                      answerHistoryListComponent,
                    ],
                  ),
                ],
              ),
              WidgetbookFolder(
                name: 'practice',
                children: [
                  WidgetbookFolder(
                    name: 'widgets',
                    children: [
                      answerReferenceNoteComponent,
                      answerVerdictBannerComponent,
                      exitPracticeIconButtonComponent,
                      practiceProgressDividerComponent,
                      practiceQuestionHeaderComponent,
                      practiceQuestionPanelComponent,
                      practiceSectionSelectorComponent,
                      practiceSessionFooterComponent,
                      sessionQuestionStatusBadgeComponent,
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  WidgetbookCategory(
    name: 'pm_app',
    children: [
      WidgetbookFolder(
        name: 'lib',
        children: [
          WidgetbookFolder(
            name: 'src',
            children: [
              WidgetbookFolder(
                name: 'onboarding',
                children: [onboardingRoadComponent],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
