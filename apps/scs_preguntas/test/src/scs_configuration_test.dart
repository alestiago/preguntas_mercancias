import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:scs_preguntas/src/scs_configuration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('names its storage', () {
    // A different name loses the progress of installed apps.
    expect(scsConfiguration.storageName, 'scs_preguntas');
    expect(scsConfiguration.questionBank.id, 'scs_enfermero');
  });

  test('its bank is bundled with the app', () async {
    final catalog = await loadQuestionCatalogFrom(
      scsConfiguration.questionBank,
    )();

    // The first onboarding page states this number.
    expect(catalog.questions, hasLength(540));
    expect(scsConfiguration.onboarding.steps.first.body, contains('540'));
  });

  test('onboarding states the length of the exam', () {
    expect(
      scsConfiguration.onboarding.steps.last.body,
      contains('30 preguntas'),
    );
  });

  test('cites the source of the questions', () {
    // The SCS allows reuse only if the source is cited.
    expect(scsConfiguration.questionCredits, contains('Servicio Canario'));
    expect(scsConfiguration.questionCredits, contains('no es oficial'));
  });
}
