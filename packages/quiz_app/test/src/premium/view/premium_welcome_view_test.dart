import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/component_library.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  Future<({List<String> calls})> pump(
    WidgetTester tester, {
    Feature feature = Feature.officialExam,
    List<Feature> benefits = const [Feature.officialExam, Feature.simulacro],
  }) async {
    final calls = <String>[];
    await tester.pumpLocalizedPage(
      PremiumWelcomeView(
        feature: feature,
        benefits: benefits,
        onContinue: () => calls.add('continue'),
        onClose: () => calls.add('close'),
      ),
    );
    await tester.pumpAndSettle();
    return (calls: calls);
  }

  testWidgets('celebrates and lists what is now unlocked', (tester) async {
    await pump(tester);

    expect(find.text('¡Ya eres Premium!'), findsOne);
    expect(
      find.text('Todo desbloqueado, sin límites, hasta el día del examen.'),
      findsOne,
    );
    expect(find.text('Exámenes oficiales ilimitados'), findsOne);
    expect(find.text('Simulacros ilimitados'), findsOne);
  });

  testWidgets('the button goes on with what the user bought it for', (
    tester,
  ) async {
    final labels = {
      Feature.officialExam: 'Empezar examen oficial',
      Feature.simulacro: 'Empezar simulacro',
      Feature.customPreset: 'Crear plantilla',
      Feature.fullSearch: 'Ver todos los resultados',
    };
    for (final MapEntry(key: feature, value: label) in labels.entries) {
      final (:calls) = await pump(tester, feature: feature);

      await tester.tap(find.text(label));

      expect(calls, ['continue'], reason: feature.name);
    }
  });

  testWidgets('closes from the top bar', (tester) async {
    final (:calls) = await pump(tester);

    await tester.tap(find.byTooltip('Cerrar'));

    expect(calls, ['close']);
  });
}
