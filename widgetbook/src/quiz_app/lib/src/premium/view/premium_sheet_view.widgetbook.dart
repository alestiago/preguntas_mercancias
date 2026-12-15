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
      name: 'Feature locked',
      builder: (context) {
        final feature = context.knobs.object.dropdown(
          label: 'Feature',
          options: Feature.values,
          initialOption: Feature.officialExam,
          labelBuilder: (feature) => feature.name,
        );
        final endsAt = context.knobs.boolean(
          label: 'Premium ends',
          initialValue: true,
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
          benefits: [
            feature,
            ...Feature.values.where((other) => other != feature),
          ],
          endsAt: endsAt ? DateTime(2027, 12, 14) : null,
          offerStatus: offer,
          price: offer == PremiumOfferStatus.ready ? '9,99 €' : null,
          purchaseStatus: purchase,
        );
        return UseCaseFrame(
          scrollable: false,
          padding: EdgeInsets.zero,
          builder: (context) => ColoredBox(
            color: UiKitTheme.of(context).colors.scrim,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AppSheet(
                style: PremiumSheetView.sheetStyle(context),
                child: PremiumSheetView(
                  state: state,
                  onBuy: () => showCallbackNotification(context, 'onBuy'),
                  onRetry: () => showCallbackNotification(context, 'onRetry'),
                ),
              ),
            ),
          ),
        );
      },
    ),
  ],
);
