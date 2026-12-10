import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../study_tip.dart';

/// One study tip on a page of its own: the illustration in a band at the top,
/// then what kind of tip it is, its title, its body and what it rests on.
///
/// [onDismissed] runs when the user taps the button at the bottom. The caller
/// decides what that means (remember the tip as seen, or just pop).
class StudyTipView extends StatelessWidget {
  /// Finds the button that closes the tip in tests.
  @visibleForTesting
  static const dismissButtonKey = ValueKey('study-tip-dismiss-button');

  /// Finds the body text in tests.
  @visibleForTesting
  static const bodyKey = ValueKey('study-tip-body');

  /// Finds the evidence behind the tip in tests.
  @visibleForTesting
  static const evidenceKey = ValueKey('study-tip-evidence');

  /// Finds the label naming the kind of tip in tests.
  @visibleForTesting
  static const kindKey = ValueKey('study-tip-kind');

  const StudyTipView({super.key, required this.tip, required this.onDismissed});

  final StudyTip tip;
  final VoidCallback onDismissed;

  /// Keeps the text to a comfortable measure, as on the onboarding pages.
  static const textMaxWidth = 320.0;

  /// The band aims for this share of the screen height...
  static const _bandScreenShare = 0.45;

  /// ...but leaves at least this much of the first screen for the text
  /// (short phones, large text), and never gets smaller than this.
  static const _minTextSpace = 260.0;
  static const _minBandHeight = 140.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final mediaQuery = MediaQuery.of(context);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bandHeight = math.max(
                  mediaQuery.padding.top + _minBandHeight,
                  math.min(
                    mediaQuery.size.height * _bandScreenShare,
                    constraints.maxHeight - _minTextSpace,
                  ),
                );
                // One scroll for the band and the text: a long tip scrolls the
                // illustration away instead of squeezing the text under it.
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(
                        key: const ValueKey('study-tip-illustration-band'),
                        height: bandHeight,
                        width: double.infinity,
                        child: ColoredBox(
                          color: theme.colors.background,
                          child: SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(32, 24, 32, 8),
                              child: ExcludeSemantics(child: tip.illustration),
                            ),
                          ),
                        ),
                      ),
                      _StudyTipText(tip: tip),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: AppContentFrame(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.pageHorizontalInset,
                  AppSpacing.space8,
                  AppLayout.pageHorizontalInset,
                  AppSpacing.space20,
                ),
                // The only action spans the full width at the bottom, within
                // thumb reach.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      key: StudyTipView.dismissButtonKey,
                      onPressed: onDismissed,
                      child: Text(l10n.studyTipDismiss),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudyTipText extends StatelessWidget {
  const _StudyTipText({required this.tip});

  final StudyTip tip;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
        vertical: AppSpacing.space24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: StudyTipView.textMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StudyTipKindPill(kind: tip.kind),
              const SizedBox(height: AppSpacing.space12),
              Text(
                tip.title,
                key: const ValueKey('study-tip-title'),
                style: theme.typography.title.copyWith(color: colors.onSurface),
              ),
              const SizedBox(height: AppSpacing.space12),
              MarkdownBody(
                key: StudyTipView.bodyKey,
                data: tip.body,
                styleSheet: MarkdownStyleSheet(
                  p: theme.typography.bodyLarge.copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                  pPadding: EdgeInsets.zero,
                  listBullet: theme.typography.bodyLarge.copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                  // Merged onto `p`, so it only sets what changes.
                  strong: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.insights_outlined,
                      size: 16,
                      color: colors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: MarkdownBody(
                      key: StudyTipView.evidenceKey,
                      data: tip.evidence,
                      styleSheet: MarkdownStyleSheet(
                        p: theme.typography.label.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                        pPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Truco", "Mito" or "Dato", each in its own colors so a myth never reads
/// like advice.
class _StudyTipKindPill extends StatelessWidget {
  const _StudyTipKindPill({required this.kind});

  final StudyTipKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final (label, icon, background, foreground) = switch (kind) {
      StudyTipKind.trick => (
        l10n.studyTipKindTrick,
        Icons.lightbulb_outline,
        colors.accentContainer,
        colors.onAccentContainer,
      ),
      StudyTipKind.myth => (
        l10n.studyTipKindMyth,
        Icons.do_not_disturb_alt,
        colors.incorrectContainer,
        colors.onIncorrectContainer,
      ),
      StudyTipKind.fact => (
        l10n.studyTipKindFact,
        Icons.menu_book_outlined,
        colors.surfaceMuted,
        colors.onSurface,
      ),
    };

    return AppPill(
      key: StudyTipView.kindKey,
      style: AppPillStyle(
        backgroundColor: background,
        iconColor: foreground,
        textStyle: TextStyle(color: foreground),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(width: AppSpacing.space4),
          Text(label),
        ],
      ),
    );
  }
}
