import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:scs_celador/main.dart';
import 'package:scs_celador_questions_bank/scs_celador_questions_bank.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows the Spanish placeholder and credits on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CeladorApp());
    await tester.pumpAndSettle();

    expect(find.text('Preguntas SCS'), findsOneWidget);
    expect(find.text('Celador/a'), findsOneWidget);
    expect(find.text('Aplicación en preparación'), findsOneWidget);
    expect(find.textContaining('Servicio Canario de la Salud'), findsOneWidget);
    expect(find.textContaining('no oficial'), findsOneWidget);
  });

  test('bundles the Celador questions and their glossary', () async {
    final loader = QuestionBankLoader(
      manifest: scsCeladorQuestionBank,
      loadString: rootBundle.loadString,
    );
    final catalog = await loader.loadCatalog();
    final glossary = await loader.loadGlossary();

    expect(catalog.questions, hasLength(300));
    expect(catalog.bySection.keys, ['CEL']);
    expect(glossary.termOf('camilla_cuchara')?.term, 'Camilla de cuchara');
  });
}
