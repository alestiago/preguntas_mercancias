import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../fixtures/widgetbook_fixtures.dart';
import '../../../../../support/callback_notification.dart';

/// The page with sample text. Each app's own tips are under its folder
/// (`pm_app/lib/src`, `scs_preguntas/lib/src`).
final studyTipViewComponent = WidgetbookComponent(
  name: 'StudyTipView',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final kind = context.knobs.object.segmented(
          label: 'Kind',
          options: StudyTipKind.values,
          initialOption: StudyTipKind.trick,
          labelBuilder: (kind) => kind.name,
        );
        return StudyTipView(
          tip: WidgetbookFixtures.studyTip(kind),
          onDismissed: () => showCallbackNotification(context, 'onDismissed'),
        );
      },
    ),
  ],
);
