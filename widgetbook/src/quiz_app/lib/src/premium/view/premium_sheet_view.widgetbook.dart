import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';
import '../../../../../support/use_case_frame.dart';

/// The sheet as it opens over the screen the user was on, in each state of
/// the price and the purchase.
final premiumSheetViewComponent = WidgetbookComponent(
  name: 'PremiumSheetView',
  useCases: [
    WidgetbookUseCase(
      name: 'Free limit reached',
      builder: (context) {
        final feature = context.knobs.object.dropdown(
          label: 'Feature',
          options: Feature.values,
          initialOption: Feature.officialExam,
          labelBuilder: (feature) => feature.name,
        );
        final freeUses = context.knobs.intOrNull.slider(
          label: 'Free uses spent (none: never free)',
          initialValue: 3,
          min: 1,
          max: 10,
        );
        final offer = context.knobs.object.dropdown(
          label: 'Price',
          options: PremiumOfferStatus.values,
          initialOption: PremiumOfferStatus.ready,
          labelBuilder: (status) => status.name,
        );
        final purchase = context.knobs.object.dropdown(
          label: 'Purchase',
          options: PremiumPurchaseStatus.values,
          initialOption: PremiumPurchaseStatus.idle,
          labelBuilder: (status) => status.name,
        );
        final state = PremiumState(
          feature: feature,
          freeUses: freeUses,
          benefits: [
            feature,
            ...Feature.values.where((other) => other != feature),
          ],
          offer: offer,
          price: offer == PremiumOfferStatus.ready ? '9,99 €' : null,
          purchase: purchase,
        );
        return UseCaseFrame(
          scrollable: false,
          padding: EdgeInsets.zero,
          builder: (context) => ColoredBox(
            color: UiKitTheme.of(context).colors.scrim,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AppSheet(
                child: PremiumSheetView(
                  state: state,
                  onBuy: () => showCallbackNotification(context, 'onBuy'),
                  onRetry: () => showCallbackNotification(context, 'onRetry'),
                  onNotNow: () => showCallbackNotification(context, 'onNotNow'),
                ),
              ),
            ),
          ),
        );
      },
    ),
  ],
);
