import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/onboarding/onboarding_content.dart';
import 'package:quiz_app/src/onboarding/widgets/onboarding_step_view.dart';
import 'package:quiz_app_test/quiz_app_test.dart';

const _bold = TextStyle(fontWeight: FontWeight.w600);

void main() {
  group('emphasizedSpans', () {
    List<(String, bool)> split(String text, List<String> emphasized) => [
      for (final span in emphasizedSpans(
        text,
        emphasized,
        emphasisStyle: _bold,
      ))
        (span.text!, span.style == _bold),
    ];

    test('keeps plain text in one span', () {
      expect(split('Sin anuncios.', []), [('Sin anuncios.', false)]);
    });

    test('emphasizes a part in the middle', () {
      expect(
        split('Preguntas del Ministerio de Transportes.', [
          'Ministerio de Transportes',
        ]),
        [
          ('Preguntas del ', false),
          ('Ministerio de Transportes', true),
          ('.', false),
        ],
      );
    });

    test('emphasizes several parts in text order', () {
      expect(split('Uno, dos y tres', ['tres', 'Uno']), [
        ('Uno', true),
        (', dos y ', false),
        ('tres', true),
      ]);
    });
  });

  group('OnboardingStepView', () {
    testWidgets('shows the body with its emphasized part in bold', (
      tester,
    ) async {
      await tester.pumpLocalizedPage(
        const OnboardingStepView(
          step: OnboardingStep(
            title: 'Título',
            body: 'Preguntas del Ministerio de Transportes.',
            emphasized: ['Ministerio de Transportes'],
          ),
          illustrationSpace: 0,
        ),
      );

      expect(
        find.text('Preguntas del Ministerio de Transportes.'),
        findsOneWidget,
      );
      final body = tester.widget<Text>(
        find.byKey(const ValueKey('onboarding-step-body')),
      );
      final bold = (body.textSpan! as TextSpan).children!
          .cast<TextSpan>()
          .where((span) => span.style?.fontWeight == FontWeight.w600)
          .map((span) => span.text);
      expect(bold, ['Ministerio de Transportes']);
    });
  });
}
