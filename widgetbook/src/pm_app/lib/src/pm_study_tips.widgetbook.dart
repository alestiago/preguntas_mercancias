import 'package:pm_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../support/pm_app_assets.dart';
import '../../../support/study_tips_story.dart';

/// The tips of Preguntas Mercancías. Pick the Mercancías theme to see them as
/// in the app.
final pmStudyTipsComponent = WidgetbookComponent(
  name: 'pmStudyTips',
  useCases: [
    WidgetbookUseCase(
      name: 'All tips',
      builder: (_) => PmAppAssets(
        child: StudyTipsStory(
          appLocalizations: pmConfiguration.localizationsDelegates,
          studyTips: pmConfiguration.studyTips,
        ),
      ),
    ),
  ],
);
