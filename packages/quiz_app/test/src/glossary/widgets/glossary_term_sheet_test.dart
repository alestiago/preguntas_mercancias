import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/glossary/widgets/glossary_term_sheet.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

void main() {
  late _FakeUrlLauncher launcher;

  setUp(() {
    final original = UrlLauncherPlatform.instance;
    launcher = _FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = original);
  });

  testWidgets('shows the term, its definition and its source', (tester) async {
    await tester.pumpLocalizedPage(
      GlossaryTermSheet(term: QuizAppFixtures.glossary().termOf('epoc')!),
    );

    expect(find.text('EPOC'), findsOneWidget);
    expect(
      find.text('Enfermedad pulmonar obstructiva crónica.'),
      findsOneWidget,
    );
    expect(find.text('Fuente: GOLD 2023 ↗'), findsOneWidget);
  });

  testWidgets('opens the source in the browser', (tester) async {
    await tester.pumpLocalizedPage(
      GlossaryTermSheet(term: QuizAppFixtures.glossary().termOf('epoc')!),
    );

    await tester.tap(find.text('Fuente: GOLD 2023 ↗'));
    await tester.pump();

    expect(launcher.launched, ['https://goldcopd.org']);
  });

  testWidgets('does nothing when the source cannot open', (tester) async {
    launcher.fails = true;
    await tester.pumpLocalizedPage(
      GlossaryTermSheet(term: QuizAppFixtures.glossary().termOf('epoc')!),
    );

    await tester.tap(find.text('Fuente: GOLD 2023 ↗'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('EPOC'), findsOneWidget);
  });

  testWidgets('shows a source without a link as plain text', (tester) async {
    await tester.pumpLocalizedPage(
      GlossaryTermSheet(
        term: GlossaryTerm(
          id: 'vih',
          term: 'VIH',
          definition: 'Virus de la inmunodeficiencia humana.',
          source: 'OMS',
        ),
      ),
    );

    expect(find.text('Fuente: OMS'), findsOneWidget);
    await tester.tap(find.text('Fuente: OMS'));
    expect(launcher.launched, isEmpty);
  });

  testWidgets('leaves out the source when there is none', (tester) async {
    await tester.pumpLocalizedPage(
      GlossaryTermSheet(
        term: GlossaryTerm(id: 'vih', term: 'VIH', definition: 'Virus.'),
      ),
    );

    expect(find.textContaining('Fuente'), findsNothing);
  });
}

class _FakeUrlLauncher extends UrlLauncherPlatform {
  final launched = <String>[];
  bool fails = false;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    if (fails) {
      throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    }
    launched.add(url);
    return true;
  }
}
