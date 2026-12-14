import 'package:quiz_app/component_library.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';

/// The screen after buying Premium, for each feature the user bought it for.
final premiumWelcomeViewComponent = WidgetbookComponent(
  name: 'PremiumWelcomeView',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final feature = context.knobs.object.dropdown(
          label: 'Bought for',
          options: Feature.values,
          initialOption: Feature.officialExam,
          labelBuilder: (feature) => feature.name,
        );
        return PremiumWelcomeView(
          feature: feature,
          benefits: [
            feature,
            ...Feature.values.where((other) => other != feature),
          ],
          onContinue: () => showCallbackNotification(context, 'onContinue'),
          onClose: () => showCallbackNotification(context, 'onClose'),
        );
      },
    ),
  ],
);
