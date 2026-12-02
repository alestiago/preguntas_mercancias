import 'package:flutter_test/flutter_test.dart';
import 'package:pm_app/src/pm_configuration.dart';
import 'package:quiz_app/quiz_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('names its storage', () {
    // A different name loses the progress of installed apps.
    expect(pmConfiguration.storageName, 'preguntas_mercancias');
    expect(pmConfiguration.questionBank.id, 'mercancias');
  });

  test('its bank is bundled with the app', () async {
    final catalog = await loadQuestionCatalogFrom(
      pmConfiguration.questionBank,
    )();

    expect(catalog.questions, hasLength(4475));
  });

  test('onboarding states the length of the exam', () {
    expect(
      pmConfiguration.onboarding.steps.last.body,
      contains('30 preguntas'),
    );
  });
}
