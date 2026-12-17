import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../fixtures/widgetbook_fixtures.dart';
import '../../../../support/account_progress_preview.dart';
import '../../../../support/callback_notification.dart';

const _shuffle = 'Shuffle answers';

final settingsPageComponent = WidgetbookComponent(
  name: 'SettingsPage',
  useCases: [
    WidgetbookUseCase(
      name: 'Account progress',
      builder: (context) {
        final account = accountProgressPreview(context, initialPremium: false);
        final shuffle = context.knobs.boolean(
          label: _shuffle,
          initialValue: true,
        );
        final glossary = context.knobs.boolean(label: 'Show glossary');
        final credits = context.knobs.boolean(label: 'Question credits');
        final resetting = context.knobs.boolean(label: 'Reset in progress');
        final state = WidgetbookState.of(context);

        return SettingsView(
          accountRows: [account],
          answerShuffleEnabled: shuffle,
          onAnswerShuffleChanged: (enabled) {
            state.updateQueryField(
              group: 'knobs',
              field: _shuffle,
              value: enabled.toString(),
            );
            showCallbackNotification(
              context,
              'onAnswerShuffleChanged',
              enabled,
            );
          },
          onResetProgress: resetting
              ? null
              : () => showCallbackNotification(context, 'onResetProgress'),
          glossaryTermCount: glossary
              ? WidgetbookFixtures.glossary.terms.length
              : 0,
          onOpenGlossary: () =>
              showCallbackNotification(context, 'onOpenGlossary'),
          onOpenExamPresets: () =>
              showCallbackNotification(context, 'onOpenExamPresets'),
          onOpenQuestionCredits: credits
              ? () => showCallbackNotification(context, 'onOpenQuestionCredits')
              : null,
          onBack: () => showCallbackNotification(context, 'onBack'),
        );
      },
    ),
  ],
);
