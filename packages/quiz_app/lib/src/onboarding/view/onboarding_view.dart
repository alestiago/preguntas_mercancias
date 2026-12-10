import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../onboarding_content.dart';
import '../widgets/onboarding_answer_shuffle_switch.dart';
import '../widgets/onboarding_illustration.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../widgets/onboarding_step_view.dart';

/// Swipeable onboarding pages with back, skip, next and start controls.
///
/// The app's steps come first. The last page asks whether to shuffle the
/// answers: it shows [answerShuffleEnabled] and reports a choice through
/// [onAnswerShuffleChanged], which the caller saves. Skipping never reaches
/// it, so the saved preference (on by default) stays.
///
/// If any page has an illustration, a full-width band fills the top of the
/// screen, behind the status bar and the back and skip buttons. All pages share
/// it, and the illustrations cross-fade with the swipe. Each page's text sits
/// below the band.
///
/// Pages can be changed with the buttons, by swiping (touch, mouse or
/// trackpad, including over the band), or with the system back button, which
/// goes to the previous page before leaving onboarding.
///
/// [onFinished] runs when the user skips or starts. The caller decides what
/// finishing means (persist the flag, or just pop).
class OnboardingView extends StatefulWidget {
  /// Finds the band behind the illustrations in tests.
  @visibleForTesting
  static const illustrationBandKey = ValueKey('onboarding-illustration-band');

  /// Finds the pages in tests.
  @visibleForTesting
  static const pageViewKey = ValueKey('onboarding-page-view');

  /// Finds the button that finishes the onboarding in tests.
  static const startButtonKey = ValueKey('onboarding-start-button');

  /// Finds the button that goes to the next page in tests.
  static const nextButtonKey = ValueKey('onboarding-next-button');

  /// Finds the button that goes back a page in tests.
  @visibleForTesting
  static const backButtonKey = ValueKey('onboarding-back-button');

  /// Finds the button that skips the onboarding in tests.
  static const skipButtonKey = ValueKey('onboarding-skip-button');

  const OnboardingView({
    super.key,
    required this.content,
    required this.onFinished,
    required this.answerShuffleEnabled,
    required this.onAnswerShuffleChanged,
  });

  final OnboardingContent content;
  final VoidCallback onFinished;
  final bool answerShuffleEnabled;

  /// Null while the preference can't be changed, as while settings load.
  final ValueChanged<bool>? onAnswerShuffleChanged;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const _pageTransition = Duration(milliseconds: 300);

  /// The back and skip row: 48 tall buttons with 8 of padding around.
  static const _topBarHeight = 64.0;

  /// The band aims for two thirds of the screen height...
  static const _bandScreenShare = 2 / 3;

  /// ...but always leaves this much for the page text (short phones, large
  /// text), and never gets smaller than this below the top bar.
  static const _minTextSpace = 240.0;
  static const _minSceneHeight = 120.0;

  final _pageController = PageController();
  var _currentIndex = 0;

  /// The app's steps, then the answer-shuffle choice.
  int get _pageCount => widget.content.steps.length + 1;

  bool get _isFirstPage => _currentIndex == 0;
  bool get _isLastPage => _currentIndex == _pageCount - 1;

  /// The fractional page while swiping, for the illustration.
  double get _page {
    final position = _pageController.hasClients
        ? _pageController.position
        : null;
    if (position == null || !position.hasContentDimensions) {
      return _currentIndex.toDouble();
    }
    return _pageController.page ?? _currentIndex.toDouble();
  }

  /// The band's height from the top edge of the screen.
  static double _bandHeight({
    required double screenHeight,
    required double availableHeight,
    required double sceneTop,
  }) {
    final preferred = screenHeight * _bandScreenShare;
    final roomForText = availableHeight - _minTextSpace;
    return math.max(
      sceneTop + _minSceneHeight,
      math.min(preferred, roomForText),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    _pageController.nextPage(duration: _pageTransition, curve: Curves.easeOut);
  }

  void _goToPreviousPage() {
    _pageController.previousPage(
      duration: _pageTransition,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mediaQuery = MediaQuery.of(context);
    final sceneTop = mediaQuery.padding.top + _topBarHeight;
    final hasIllustrations = widget.content.hasIllustrations;
    final answerShuffleStep = OnboardingStep(
      title: l10n.onboardingAnswerShuffleTitle,
      body: l10n.onboardingAnswerShuffleBody,
      illustration: widget.content.answerShuffleIllustration,
    );

    return PopScope(
      canPop: _isFirstPage,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goToPreviousPage();
        }
      },
      // The band runs behind the status bar, so keep its icons dark.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final bandHeight = !hasIllustrations
                        ? sceneTop
                        : _bandHeight(
                            screenHeight: mediaQuery.size.height,
                            availableHeight: constraints.maxHeight,
                            sceneTop: sceneTop,
                          );

                    return Stack(
                      children: [
                        if (hasIllustrations)
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: bandHeight,
                            child: ColoredBox(
                              key: OnboardingView.illustrationBandKey,
                              color: UiKitTheme.of(context).colors.background,
                            ),
                          ),
                        // The pages cover the band too, so swiping over the
                        // illustration changes the page. Each page leaves the
                        // band's height empty at the top.
                        PageView(
                          key: OnboardingView.pageViewKey,
                          controller: _pageController,
                          // Flutter only drags scrollables with touch by
                          // default. Allow mouse and trackpad too, so swiping
                          // works on web.
                          scrollBehavior: ScrollConfiguration.of(context)
                              .copyWith(
                                dragDevices: PointerDeviceKind.values.toSet(),
                              ),
                          onPageChanged: (index) =>
                              setState(() => _currentIndex = index),
                          children: [
                            for (final step in widget.content.steps)
                              OnboardingStepView(
                                step: step,
                                illustrationSpace: bandHeight,
                              ),
                            OnboardingStepView(
                              step: answerShuffleStep,
                              illustrationSpace: bandHeight,
                              child: OnboardingAnswerShuffleSwitch(
                                answerShuffleEnabled:
                                    widget.answerShuffleEnabled,
                                onChanged: widget.onAnswerShuffleChanged,
                              ),
                            ),
                          ],
                        ),
                        // One shared band over the pages, so it stays put
                        // while they slide. It ignores pointers: drags fall
                        // through to the PageView.
                        if (hasIllustrations)
                          Positioned(
                            top: sceneTop,
                            left: 0,
                            right: 0,
                            height: bandHeight - sceneTop,
                            child: IgnorePointer(
                              child: AnimatedBuilder(
                                animation: _pageController,
                                builder: (context, _) => OnboardingIllustration(
                                  illustrations: [
                                    for (final step in widget.content.steps)
                                      step.illustration,
                                    answerShuffleStep.illustration,
                                  ],
                                  page: _page,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: SafeArea(
                            bottom: false,
                            child: _buildTopBar(l10n),
                          ),
                        ),
                      ],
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: OnboardingPageIndicator(
                            pageCount: _pageCount,
                            currentIndex: _currentIndex,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space20),
                        // The main action spans the full width at the
                        // bottom, within thumb reach.
                        if (_isLastPage)
                          AppButton(
                            key: OnboardingView.startButtonKey,
                            onPressed: widget.onFinished,
                            child: Text(l10n.onboardingStart),
                          )
                        else
                          AppButton(
                            key: OnboardingView.nextButtonKey,
                            onPressed: _goToNextPage,
                            trailing: const Icon(Icons.arrow_forward),
                            child: Text(l10n.onboardingNext),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Back sits top left, where people look for it; skip top right. Both keep
  /// their space when hidden so nothing jumps between pages.
  Widget _buildTopBar(AppLocalizations l10n) {
    return AppContentFrame(
      child: SizedBox(
        height: _topBarHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Visibility(
                visible: !_isFirstPage,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: IconButton(
                  key: OnboardingView.backButtonKey,
                  onPressed: _isFirstPage ? null : _goToPreviousPage,
                  tooltip: l10n.onboardingBack,
                  icon: const BackButtonIcon(),
                ),
              ),
              Visibility(
                visible: !_isLastPage,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: AppButton(
                  key: OnboardingView.skipButtonKey,
                  kind: AppButtonKind.quiet,
                  style: AppButtonStyle(
                    foregroundColor: UiKitTheme.of(context)
                        .colors
                        .onSurfaceMuted,
                  ),
                  onPressed: _isLastPage ? null : widget.onFinished,
                  child: Text(l10n.onboardingSkip),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
