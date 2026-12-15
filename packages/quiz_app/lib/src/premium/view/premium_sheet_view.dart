import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../cubit/premium_cubit.dart';
import '../widgets/premium_emblem.dart';
import 'premium_benefit_text.dart';

/// The content of the Premium sheet, on Premium's green: the medal, what
/// Premium gives, what it costs and until when, and the button to buy it.
///
/// It has no button to close it: the user swipes it down or taps outside.
/// It only shows [state]; `PremiumSheet` connects it to a `PremiumCubit`, and
/// shows it in a sheet styled with [sheetStyle].
class PremiumSheetView extends StatelessWidget {
  const PremiumSheetView({
    super.key,
    required this.state,
    required this.onBuy,
    required this.onRetry,
  });

  /// Finds the button that buys Premium in tests.
  static const buyButtonKey = ValueKey('premium-sheet-buy');

  /// The sheet this view goes in: Premium's green, with a gold outline.
  static AppSheetStyle sheetStyle(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppSheetStyle(
      backgroundColor: colors.premium,
      handleColor: colors.premiumAccent.withValues(alpha: 0.5),
      side: BorderSide(color: colors.premiumAccent.withValues(alpha: 0.55)),
    );
  }

  final PremiumState state;

  /// Opens the store's payment sheet.
  final VoidCallback onBuy;

  /// Asks the store for the price again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final muted = colors.onPremium.withValues(alpha: 0.78);
    final note = _note(l10n);

    return DefaultTextStyle.merge(
      style: TextStyle(color: colors.onPremium),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Crest(tag: _DurationTag(label: l10n.premiumSheetDuration)),
            const SizedBox(height: AppSpacing.space8),
            _Eyebrow(label: l10n.entitlementPremium),
            const SizedBox(height: AppSpacing.space8),
            Semantics(
              header: true,
              child: Text(
                l10n.premiumSheetTitle,
                textAlign: TextAlign.center,
                style: theme.typography.title,
              ),
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              l10n.premiumSheetBody,
              textAlign: TextAlign.center,
              style: theme.typography.body.copyWith(color: muted),
            ),
            if (state.benefits.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space16),
              _Benefits(
                children: [
                  for (final (index, feature) in state.benefits.indexed)
                    Text(
                      premiumBenefitText(l10n, feature),
                      // The feature the user tried stands out.
                      style: index == 0 && feature == state.feature
                          ? const TextStyle(fontWeight: FontWeight.w600)
                          : null,
                    ),
                ],
              ),
            ],
            if (state.price case final price?) ...[
              const SizedBox(height: AppSpacing.space16),
              _Breakdown(
                lines: [
                  (
                    Text(l10n.premiumSheetPaidToday),
                    Text(
                      price,
                      style: theme.typography.heading.copyWith(
                        color: colors.premiumAccent,
                      ),
                    ),
                  ),
                  if (state.endsAt case final endsAt?)
                    (
                      Text(l10n.premiumSheetEndsOn),
                      Text(
                        intl.DateFormat.yMMMd(l10n.localeName).format(endsAt),
                      ),
                    ),
                  (
                    Text(l10n.premiumSheetRenewal),
                    Text(l10n.premiumSheetRenewalNone),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.space16),
            if (state.offerStatus == PremiumOfferStatus.storeUnavailable)
              AppButton(
                kind: AppButtonKind.secondary,
                onPressed: onRetry,
                style: AppButtonStyle(
                  backgroundColor: const Color(0x00000000),
                  foregroundColor: colors.premiumAccent,
                  side: BorderSide(color: colors.premiumAccent),
                ),
                child: Text(l10n.retry),
              )
            else
              _BuyButton(state: state, onBuy: onBuy),
            const SizedBox(height: AppSpacing.space12),
            Text(
              note.text,
              textAlign: TextAlign.center,
              style: theme.typography.body.copyWith(
                color: note.isProblem ? colors.onPremium : muted,
                fontWeight: note.isProblem ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The line under the buy button: what went wrong, or how the payment is.
  ({String text, bool isProblem}) _note(AppLocalizations l10n) {
    switch (state.purchaseStatus) {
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
    return switch (state.offerStatus) {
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

/// The gold button that buys Premium, with the price once it is known.
class _BuyButton extends StatelessWidget {
  const _BuyButton({required this.state, required this.onBuy});

  final PremiumState state;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final busy =
        state.purchaseStatus == PremiumPurchaseStatus.buying ||
        state.offerStatus == PremiumOfferStatus.loading;

    return AppButton(
      key: PremiumSheetView.buyButtonKey,
      onPressed: state.canBuy ? onBuy : null,
      style: AppButtonStyle(
        backgroundColor: colors.premiumAccent,
        foregroundColor: colors.onPremiumAccent,
        disabledBackgroundColor: colors.premiumAccent.withValues(alpha: 0.4),
        disabledForegroundColor: colors.onPremiumAccent.withValues(alpha: 0.7),
        height: 52,
        borderRadius: BorderRadius.circular(12),
      ),
      leading: busy
          ? SizedBox.square(
              dimension: 18,
              child: AppLoadingIndicator(
                style: AppLoadingIndicatorStyle(color: colors.onPremiumAccent),
              ),
            )
          : null,
      child: Text(switch (state.price) {
        final price? => l10n.premiumSheetBuy(price),
        null => l10n.premiumSheetBuyWithoutPrice,
      }),
    );
  }
}

/// The medal in a soft gold glow and two rings, with [tag] in the top right
/// corner.
class _Crest extends StatelessWidget {
  const _Crest({required this.tag});

  /// Its height, which holds the outer ring.
  static const _height = 136.0;

  /// Sparkles around the medal.
  static const _sparkles = [
    PremiumSpeck(PremiumSpeckShape.sparkle, center: Offset(-86, -30), size: 12),
    PremiumSpeck(
      PremiumSpeckShape.sparkle,
      center: Offset(78, -45),
      size: 9,
      tone: PremiumSpeckTone.soft,
    ),
    PremiumSpeck(PremiumSpeckShape.sparkle, center: Offset(92, 26), size: 11),
    PremiumSpeck(
      PremiumSpeckShape.sparkle,
      center: Offset(-70, 40),
      size: 8,
      tone: PremiumSpeckTone.soft,
    ),
  ];

  final Widget tag;

  @override
  Widget build(BuildContext context) {
    final gold = UiKitTheme.of(context).colors.premiumAccent;

    Widget ring(double diameter, double alpha) => Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: gold.withValues(alpha: alpha)),
      ),
    );

    return SizedBox(
      height: _height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            child: Container(
              width: _height,
              height: _height,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    gold.withValues(alpha: 0.22),
                    gold.withValues(alpha: 0.06),
                    gold.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),
          ring(_height, 0.12),
          ring(112, 0.24),
          const PremiumEmblem(
            diameter: 72,
            size: Size(210, _height),
            specks: _sparkles,
            surface: PremiumEmblemSurface.premium,
          ),
          Positioned(top: 0, right: 0, child: tag),
        ],
      ),
    );
  }
}

/// How long Premium lasts, in capitals in a gold outline.
class _DurationTag extends StatelessWidget {
  const _DurationTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final gold = theme.colors.premiumAccent;

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: gold),
            borderRadius: BorderRadius.circular(AppLayout.pillRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: AppSpacing.space4,
            ),
            child: Text(
              label.toUpperCase(),
              style: theme.typography.label.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "PREMIUM" in spaced gold capitals between two short gold lines.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final gold = theme.colors.premiumAccent;
    final line = Container(
      width: 24,
      height: AppLayout.hairline,
      color: gold.withValues(alpha: 0.6),
    );

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            line,
            Text(
              label.toUpperCase(),
              style: theme.typography.label.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.4,
                color: gold,
              ),
            ),
            line,
          ],
        ),
      ),
    );
  }
}

/// What Premium gives, each with a gold check, in a card with a gold
/// outline.
class _Benefits extends StatelessWidget {
  const _Benefits({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final divider = Container(
      height: AppLayout.hairline,
      color: colors.onPremium.withValues(alpha: 0.08),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.onPremium.withValues(alpha: 0.04),
        border: Border.all(color: colors.premiumAccent.withValues(alpha: 0.32)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) divider,
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space16,
                vertical: 11,
              ),
              child: Row(
                spacing: AppSpacing.space12,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.check,
                      size: 18,
                      color: colors.premiumAccent,
                    ),
                  ),
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.typography.body,
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What buying costs, line by line like a receipt: a label on the left and
/// its value on the right, between dashed lines.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.lines});

  final List<(Widget label, Widget value)> lines;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x2E000000),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, (label, value)) in lines.indexed) ...[
              if (index > 0)
                CustomPaint(
                  size: const Size.fromHeight(AppLayout.hairline),
                  painter: _DashedLinePainter(
                    color: colors.premiumAccent.withValues(alpha: 0.3),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: DefaultTextStyle.merge(
                          style: theme.typography.body.copyWith(
                            color: colors.onPremium.withValues(alpha: 0.82),
                          ),
                          child: label,
                        ),
                      ),
                      DefaultTextStyle.merge(
                        style: theme.typography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        child: value,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  static const _dash = 4.0;
  static const _gap = 3.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += _dash + _gap) {
      canvas.drawLine(Offset(x, y), Offset(x + _dash, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      color != oldDelegate.color;
}
