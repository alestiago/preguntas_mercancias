import 'package:flutter/widgets.dart';
import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/account_preview.dart';
import '../../../../support/callback_notification.dart';

final accountViewComponent = WidgetbookComponent(
  name: 'AccountView',
  useCases: [
    WidgetbookUseCase(
      name: 'Linked Premium',
      builder: (context) {
        final method = context.knobs.object.segmented(
          label: 'Linked via',
          options: AccountMethod.values,
          labelBuilder: (method) =>
              method == AccountMethod.google ? 'Google' : 'Email',
        );
        final sessions = context.knobs.int.slider(
          label: 'Initial sessions',
          min: 1,
          max: AccountPreview.deviceLimit,
          initialValue: AccountPreview.deviceLimit,
        );
        return AccountPreview(
          key: ValueKey(sessions),
          method: method,
          sessions: sessions,
          onBack: () => showCallbackNotification(context, 'onBack'),
        );
      },
    ),
  ],
);
