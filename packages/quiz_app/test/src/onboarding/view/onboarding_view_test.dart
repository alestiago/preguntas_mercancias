import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/onboarding/onboarding_content.dart';
import 'package:quiz_app/src/onboarding/view/onboarding_view.dart';
import 'package:quiz_app/src/onboarding/widgets/onboarding_illustration.dart';
import 'package:quiz_app/src/onboarding/widgets/onboarding_step_view.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:ui_kit/ui_kit.dart';

const _steps = [
  OnboardingStep(title: 'Uno', body: 'Primero', illustration: _Illustration()),
  OnboardingStep(title: 'Dos', body: 'Segundo', illustration: _Illustration()),
  OnboardingStep(title: 'Tres', body: 'Tercero', illustration: _Illustration()),
];

final _textOnlySteps = [
  for (final step in _steps) OnboardingStep(title: step.title, body: step.body),
];

const _skip = ValueKey('onboarding-skip-button');
const _next = ValueKey('onboarding-next-button');
const _start = ValueKey('onboarding-start-button');
const _back = ValueKey('onboarding-back-button');
const _pageView = ValueKey('onboarding-page-view');
const _shuffleRow = ValueKey('onboarding-answer-shuffle-switch');

void main() {
  group('OnboardingView', () {
    late int finishedCount;
    late List<bool> answerShuffleChanges;

    Future<void> pumpView(
      WidgetTester tester, {
      bool withIllustration = true,
      bool answerShuffleEnabled = true,
      bool canChangeAnswerShuffle = true,
    }) async {
      finishedCount = 0;
      answerShuffleChanges = [];
      await tester.pumpLocalizedPage(
        OnboardingView(
          content: OnboardingContent(
            steps: withIllustration ? _steps : _textOnlySteps,
            answerShuffleIllustration: withIllustration
                ? const _Illustration()
                : null,
          ),
          onFinished: () => finishedCount += 1,
          answerShuffleEnabled: answerShuffleEnabled,
          onAnswerShuffleChanged: canChangeAnswerShuffle
              ? answerShuffleChanges.add
              : null,
        ),
      );
    }

    Future<void> goToLastPage(WidgetTester tester) async {
      for (var i = 0; i < _steps.length; i++) {
        await tester.tap(find.byKey(_next));
        await tester.pumpAndSettle();
      }
    }

    AppSwitch shuffleSwitch(WidgetTester tester) => tester.widget<AppSwitch>(
      find.descendant(
        of: find.byKey(_shuffleRow),
        matching: find.byType(AppSwitch),
      ),
    );

    testWidgets('starts on the first step with skip and next', (tester) async {
      await pumpView(tester);

      expect(find.text('Uno'), findsOneWidget);
      expect(find.text('Primero'), findsOneWidget);
      expect(find.text('Saltar'), findsOneWidget);
      expect(find.text('Siguiente'), findsOneWidget);
      expect(find.byKey(_start), findsNothing);
      expect(find.bySemanticsLabel('Página 1 de 4'), findsOneWidget);
      // Kept in the tree (maintainSize) so the layout doesn't jump, but hidden.
      expect(find.byKey(_back).hitTestable(), findsNothing);
    });

    testWidgets('the band spans the width and most of a phone screen', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpView(tester);

      final screen = tester.getSize(find.byType(OnboardingView));
      final band = tester.getRect(
        find.byKey(const ValueKey('onboarding-illustration-band')),
      );

      expect(band.left, 0);
      expect(band.top, 0);
      expect(band.width, screen.width);
      expect(band.height, greaterThan(screen.height / 2));
      expect(band.height, lessThanOrEqualTo(screen.height * 2 / 3));
    });

    testWidgets('the band leaves room for the text on a short screen', (
      tester,
    ) async {
      // The default test surface is 800 x 600, like a landscape phone.
      await pumpView(tester);

      final screen = tester.getSize(find.byType(OnboardingView));
      final band = tester.getRect(
        find.byKey(const ValueKey('onboarding-illustration-band')),
      );
      final next = tester.getRect(find.byKey(_next));

      expect(band.height, lessThan(screen.height * 2 / 3));
      expect(next.top - band.bottom, greaterThanOrEqualTo(200));
    });

    testWidgets('keeps the body text to the title measure', (tester) async {
      await pumpView(tester);

      final body = tester.getRect(
        find.byKey(const ValueKey('onboarding-step-body')).first,
      );

      expect(body.width, lessThanOrEqualTo(OnboardingStepView.textMaxWidth));
    });

    testWidgets('back is top left, skip top right, next spans the bottom', (
      tester,
    ) async {
      await pumpView(tester);
      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();

      final screen = tester.getSize(find.byType(OnboardingView));
      final back = tester.getRect(find.byKey(_back));
      final skip = tester.getRect(find.byKey(_skip));
      final next = tester.getRect(find.byKey(_next));

      expect(find.byTooltip('Atrás'), findsOneWidget);
      expect(back.center.dx, lessThan(screen.width / 4));
      expect(back.center.dy, lessThan(screen.height / 8));
      expect(skip.center.dx, greaterThan(screen.width * 3 / 4));
      expect(skip.center.dy, closeTo(back.center.dy, 1));
      expect(next.center.dy, greaterThan(screen.height * 7 / 8));
      expect(next.width, greaterThan(screen.width * 0.8));
    });

    testWidgets('back returns to the previous step', (tester) async {
      await pumpView(tester);

      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_back));
      await tester.pumpAndSettle();

      expect(find.text('Uno'), findsOneWidget);
      expect(find.bySemanticsLabel('Página 1 de 4'), findsOneWidget);
    });

    testWidgets('swiping right returns to the previous step', (tester) async {
      await pumpView(tester);

      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();
      await tester.fling(find.byKey(_pageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Uno'), findsOneWidget);
    });

    testWidgets('dragging with a mouse changes the step', (tester) async {
      await pumpView(tester);

      await tester.drag(
        find.byKey(_pageView),
        const Offset(-500, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(find.text('Dos'), findsOneWidget);
    });

    testWidgets('system back goes to the previous step', (tester) async {
      await pumpView(tester);

      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Uno'), findsOneWidget);
      expect(finishedCount, 0);
    });

    testWidgets(
      'the illustration follows a half swipe and settles on the page',
      (tester) async {
        await pumpView(tester);
        double illustrationPage() => tester
            .widget<OnboardingIllustration>(find.byType(OnboardingIllustration))
            .page;

        expect(illustrationPage(), 0);

        final pageWidth = tester.getSize(find.byKey(_pageView)).width;
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(_pageView)),
        );
        await gesture.moveBy(Offset(-pageWidth * 0.3, 0));
        await tester.pump();

        expect(illustrationPage(), closeTo(0.3, 0.05));
        // The band is shared: one, not one per page.
        expect(find.byType(OnboardingIllustration), findsOneWidget);

        await gesture.moveBy(Offset(-pageWidth * 0.4, 0));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(illustrationPage(), 1);
        expect(find.text('Dos'), findsOneWidget);
      },
    );

    testWidgets('next advances one step at a time', (tester) async {
      await pumpView(tester);

      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();

      expect(find.text('Dos'), findsOneWidget);
      expect(find.bySemanticsLabel('Página 2 de 4'), findsOneWidget);
      expect(finishedCount, 0);
    });

    testWidgets('swiping advances', (tester) async {
      await pumpView(tester);

      await tester.fling(
        find.byKey(const ValueKey('onboarding-page-view')),
        const Offset(-400, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Dos'), findsOneWidget);
    });

    testWidgets('skip finishes from any step but the last', (tester) async {
      await pumpView(tester);

      await tester.tap(find.byKey(_skip));
      await tester.pump();

      expect(finishedCount, 1);
    });

    testWidgets('the answer-shuffle choice comes after the app steps', (
      tester,
    ) async {
      await pumpView(tester);

      for (var i = 0; i < _steps.length - 1; i++) {
        await tester.tap(find.byKey(_next));
        await tester.pumpAndSettle();
      }

      expect(find.text('Tres'), findsOneWidget);
      expect(find.byKey(_next), findsOneWidget);
      expect(find.byKey(_start), findsNothing);

      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();

      expect(find.text('¿Mezclamos las respuestas?'), findsOneWidget);
      expect(find.text('Mezclar las respuestas'), findsOneWidget);
      expect(find.text('Recomendado'), findsOneWidget);
    });

    testWidgets('last step shows start instead of skip and next', (
      tester,
    ) async {
      await pumpView(tester);
      await goToLastPage(tester);

      expect(find.text('¿Mezclamos las respuestas?'), findsOneWidget);
      expect(find.byKey(_next), findsNothing);
      // Kept in the tree (maintainSize) so the layout doesn't jump, but hidden.
      expect(find.text('Saltar').hitTestable(), findsNothing);
      expect(find.bySemanticsLabel('Página 4 de 4'), findsOneWidget);

      await tester.tap(find.byKey(_start));
      await tester.pump();

      expect(finishedCount, 1);
    });

    testWidgets('shows the saved answer-shuffle preference', (tester) async {
      await pumpView(tester, answerShuffleEnabled: false);
      await goToLastPage(tester);

      expect(shuffleSwitch(tester).value, isFalse);
    });

    testWidgets('reports a tap on the row or the switch without finishing', (
      tester,
    ) async {
      await pumpView(tester);
      await goToLastPage(tester);
      await tester.ensureVisible(find.byKey(_shuffleRow));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mezclar las respuestas'));
      await tester.pump();
      await tester.tap(find.byType(AppSwitch));
      await tester.pump();

      // The view shows what its caller passes, which stays on here.
      expect(answerShuffleChanges, [false, false]);
      expect(finishedCount, 0);
    });

    testWidgets('the answer-shuffle switch is read-only without a callback', (
      tester,
    ) async {
      await pumpView(tester, canChangeAnswerShuffle: false);
      await goToLastPage(tester);
      await tester.ensureVisible(find.byKey(_shuffleRow));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_shuffleRow));
      await tester.pump();

      expect(answerShuffleChanges, isEmpty);
      expect(shuffleSwitch(tester).onChanged, isNull);
    });

    testWidgets('has only text without an illustration', (tester) async {
      await pumpView(tester, withIllustration: false);

      expect(find.text('Uno'), findsOneWidget);
      expect(find.byType(_Illustration), findsNothing);
      expect(
        find.byKey(const ValueKey('onboarding-illustration-band')),
        findsNothing,
      );

      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();

      expect(find.text('Dos'), findsOneWidget);
    });
  });
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
