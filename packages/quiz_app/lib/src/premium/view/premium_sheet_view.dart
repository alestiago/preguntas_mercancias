import 'package:flutter/material.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../cubit/premium_cubit.dart';

/// The content of the Premium sheet: why the feature stopped, what Premium
/// gives, its price and the button to buy it.
///
/// It only shows [state]; `PremiumSheet` connects it to a `PremiumCubit`.
class PremiumSheetView extends StatelessWidget {
  /// Finds the button that buys Premium in tests.
  static const buyButtonKey = ValueKey('premium-sheet-buy');

  /// Finds the button that closes the sheet without buying in tests.
  static const notNowButtonKey = ValueKey('premium-sheet-not-now');

  const PremiumSheetView({
    super.key,
    required this.state,
    required this.onBuy,
    required this.onRetry,
    required this.onNotNow,
  });

  final PremiumState state;

  /// Opens the store's payment sheet.
  final VoidCallback onBuy;

  /// Asks the store for the price again.
  final VoidCallback onRetry;

  /// Closes the sheet without buying.
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final buying = state.purchase == PremiumPurchaseStatus.buying;
    final note = _note(l10n);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(_title(l10n), style: theme.typography.heading),
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(
            l10n.premiumSheetBody,
            style: theme.typography.body.copyWith(color: colors.onSurfaceMuted),
          ),
          if (state.benefits.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space16),
            AppCheckList(
              items: [
                for (final (index, feature) in state.benefits.indexed)
                  AppCheckListItem(
                    title: Text(
                      _benefit(l10n, feature),
                      // The feature the user tried stands out.
                      style: index == 0 && feature == state.feature
                          ? const TextStyle(fontWeight: FontWeight.w600)
                          : null,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.space20),
          if (state.offer == PremiumOfferStatus.storeUnavailable)
            AppButton(
              kind: AppButtonKind.secondary,
              onPressed: onRetry,
              child: Text(l10n.retry),
            )
          else
            AppButton(
              key: PremiumSheetView.buyButtonKey,
              onPressed: state.canBuy ? onBuy : null,
              leading: buying || state.offer == PremiumOfferStatus.loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: AppLoadingIndicator(),
                    )
                  : null,
              child: Text(switch (state.price) {
                final price? => l10n.premiumSheetBuy(price),
                null => l10n.premiumSheetBuyWithoutPrice,
              }),
            ),
          const SizedBox(height: AppSpacing.space8),
          Text(
            note.text,
            textAlign: TextAlign.center,
            style: theme.typography.label.copyWith(
              fontWeight: FontWeight.w400,
              color: note.isProblem
                  ? colors.onIncorrectContainer
                  : colors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          Center(
            child: AppButton(
              key: PremiumSheetView.notNowButtonKey,
              kind: AppButtonKind.quiet,
              onPressed: onNotNow,
              child: Text(l10n.premiumSheetNotNow),
            ),
          ),
        ],
      ),
    );
  }

  String _title(AppLocalizations l10n) {
    final count = state.freeUses;
    if (count == null) return l10n.premiumSheetTitle;
    return switch (state.feature) {
      Feature.officialExam => l10n.premiumSheetOfficialExamsSpent(count),
      Feature.simulacro => l10n.premiumSheetSimulacrosSpent(count),
      Feature.customPreset => l10n.premiumSheetCustomPresetsSpent(count),
      Feature.fullSearch => l10n.premiumSheetFullSearchesSpent(count),
    };
  }

  /// What Premium gives of [feature]. The texts say "unlimited": a grant
  /// that is still limited needs texts of its own.
  static String _benefit(AppLocalizations l10n, Feature feature) {
    return switch (feature) {
      Feature.officialExam => l10n.premiumBenefitOfficialExam,
      Feature.simulacro => l10n.premiumBenefitSimulacro,
      Feature.customPreset => l10n.premiumBenefitCustomPreset,
      Feature.fullSearch => l10n.premiumBenefitFullSearch,
    };
  }

  /// The line under the buy button: what went wrong, or how the payment is.
  ({String text, bool isProblem}) _note(AppLocalizations l10n) {
    switch (state.purchase) {
      case PremiumPurchaseStatus.pending:
        return (text: l10n.premiumSheetPending, isProblem: false);
      case PremiumPurchaseStatus.storeUnavailable:
        return (text: l10n.premiumSheetStoreUnavailable, isProblem: true);
      case PremiumPurchaseStatus.paymentNotAllowed:
        return (text: l10n.premiumSheetPaymentNotAllowed, isProblem: true);
      case PremiumPurchaseStatus.failed:
        return (text: l10n.premiumSheetPurchaseFailed, isProblem: true);
      case PremiumPurchaseStatus.idle || PremiumPurchaseStatus.buying:
        break;
    }
    return switch (state.offer) {
      PremiumOfferStatus.notForSale => (
        text: l10n.premiumSheetNotForSale,
        isProblem: false,
      ),
      PremiumOfferStatus.storeUnavailable => (
        text: l10n.premiumSheetStoreUnavailable,
        isProblem: true,
      ),
      PremiumOfferStatus.loading || PremiumOfferStatus.ready => (
        text: l10n.premiumSheetOneTimePayment,
        isProblem: false,
      ),
    };
  }
}
