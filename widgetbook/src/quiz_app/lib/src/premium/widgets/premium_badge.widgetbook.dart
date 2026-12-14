import 'package:flutter/widgets.dart';
import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

/// The Premium mark next to a title, and at other sizes. Its medal is
/// `PremiumIcon`, so changing the icon shows here.
final premiumBadgeComponent = WidgetbookComponent(
  name: 'PremiumBadge',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => Center(
        child: PremiumBadge(
          size: context.knobs.double.slider(
            label: 'Size',
            initialValue: PremiumBadge.defaultSize,
            min: 14,
            max: 64,
          ),
        ),
      ),
    ),
  ],
);
