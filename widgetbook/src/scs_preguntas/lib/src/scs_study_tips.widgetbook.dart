import 'package:scs_preguntas/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../support/study_tips_story.dart';

/// The tips of Preguntas SCS Enfermería. Pick the SCS Enfermería theme to see
/// them as in the app.
final scsStudyTipsComponent = WidgetbookComponent(
  name: 'scsStudyTips',
  useCases: [
    WidgetbookUseCase(
      name: 'All tips',
      builder: (_) => StudyTipsStory(
        appLocalizations: scsConfiguration.localizationsDelegates,
        studyTips: scsConfiguration.studyTips,
      ),
    ),
  ],
);
