import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/tips/study_tip.dart';
import 'package:quiz_app/src/tips/view/study_tip_view.dart';
import 'package:quiz_app_test/quiz_app_test.dart';

StudyTip _tip({StudyTipKind kind = StudyTipKind.trick}) => StudyTip(
  id: 'all_correct_option',
  kind: kind,
  title: '«Todas son correctas» suele ser la buena',
  body: 'Acierta **casi 2 de cada 3 veces**.',
  evidence: 'Correcta en el 64 % de 401 preguntas.',
  illustration: const SizedBox(key: ValueKey('tip-illustration')),
);

void main() {
  group('StudyTipView', () {
    testWidgets('shows the illustration, title, body and evidence', (
      tester,
    ) async {
      await tester.pumpLocalizedPage(
        StudyTipView(tip: _tip(), onDismissed: () {}),
      );

      expect(find.byKey(const ValueKey('tip-illustration')), findsOneWidget);
      expect(
        find.text('«Todas son correctas» suele ser la buena'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('study-tip-body')),
          matching: find.textContaining(
            'casi 2 de cada 3 veces',
            findRichText: true,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('study-tip-evidence')),
          matching: find.textContaining('64 % de 401', findRichText: true),
        ),
        findsOneWidget,
      );
    });

    testWidgets('names the kind of tip', (tester) async {
      for (final (kind, label) in [
        (StudyTipKind.trick, 'Truco'),
        (StudyTipKind.myth, 'Mito'),
        (StudyTipKind.fact, 'Dato'),
      ]) {
        await tester.pumpLocalizedPage(
          StudyTipView(
            tip: _tip(kind: kind),
            onDismissed: () {},
          ),
        );

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('study-tip-kind')),
            matching: find.text(label),
          ),
          findsOneWidget,
          reason: '$kind',
        );
      }
    });

    testWidgets('hides the illustration from screen readers', (tester) async {
      await tester.pumpLocalizedPage(
        StudyTipView(
          tip: StudyTip(
            id: 'tip',
            kind: StudyTipKind.fact,
            title: 'Título',
            body: 'Cuerpo',
            evidence: 'Datos',
            illustration: const Text('Dibujo'),
          ),
          onDismissed: () {},
        ),
      );

      expect(find.bySemanticsLabel('Dibujo'), findsNothing);
      expect(find.bySemanticsLabel('Título'), findsOneWidget);
    });

    testWidgets('reports the dismiss button', (tester) async {
      var dismissed = 0;
      await tester.pumpLocalizedPage(
        StudyTipView(tip: _tip(), onDismissed: () => dismissed++),
      );

      await tester.tap(find.byKey(const ValueKey('study-tip-dismiss-button')));

      expect(find.text('Entendido'), findsOneWidget);
      expect(dismissed, 1);
    });

    testWidgets('fits a short screen with large text', (tester) async {
      tester.view.physicalSize = const Size(360, 560);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpLocalizedPage(
        StudyTipView(tip: _tip(), onDismissed: () {}),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('study-tip-dismiss-button')),
        findsOneWidget,
      );
    });
  });
}
