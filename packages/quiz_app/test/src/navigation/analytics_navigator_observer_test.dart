import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:quiz_app/src/navigation/analytics_navigator_observer.dart';
import 'package:quiz_app/src/navigation/app_navigator.dart';
import 'package:quiz_app/src/navigation/app_page.dart';
import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  late FakeAnalyticsClient client;

  setUp(() => client = FakeAnalyticsClient());

  /// An app whose first route is not an [AppPage], as in the real app.
  Future<BuildContext> pumpNavigator(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [
          AnalyticsNavigatorObserver(enabledTestAnalytics(client)),
        ],
        home: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return context;
  }

  testWidgets('counts a page when it opens', (tester) async {
    final context = await pumpNavigator(tester);

    AppNavigator.push<void>(context, const _Page(AnalyticsScreen.settings));
    await tester.pumpAndSettle();

    expect(client.screens, [AnalyticsScreen.settings.id]);
  });

  testWidgets('counts a page again when the user comes back to it', (
    tester,
  ) async {
    final context = await pumpNavigator(tester);
    AppNavigator.push<void>(context, const _Page(AnalyticsScreen.settings));
    await tester.pumpAndSettle();
    AppNavigator.push<void>(
      tester.element(find.byType(_Page)),
      const _Page(AnalyticsScreen.glossary),
    );
    await tester.pumpAndSettle();

    AppNavigator.pop(tester.element(find.byType(_Page).last));
    await tester.pumpAndSettle();

    expect(client.screens, [
      AnalyticsScreen.settings.id,
      AnalyticsScreen.glossary.id,
      AnalyticsScreen.settings.id,
    ]);
  });

  testWidgets('counts the page that replaces another', (tester) async {
    final context = await pumpNavigator(tester);
    AppNavigator.push<void>(context, const _Page(AnalyticsScreen.practice));
    await tester.pumpAndSettle();

    AppNavigator.replace<void, void>(
      tester.element(find.byType(_Page)),
      const _Page(AnalyticsScreen.practiceSummary),
    );
    await tester.pumpAndSettle();

    expect(client.screens, [
      AnalyticsScreen.practice.id,
      AnalyticsScreen.practiceSummary.id,
    ]);
  });

  testWidgets('a dialog is not a screen, and closing it counts nothing', (
    tester,
  ) async {
    final context = await pumpNavigator(tester);
    AppNavigator.push<void>(context, const _Page(AnalyticsScreen.settings));
    await tester.pumpAndSettle();

    showDialog<void>(
      context: tester.element(find.byType(_Page)),
      builder: (_) => const Text('dialog'),
    );
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('dialog'))).pop();
    await tester.pumpAndSettle();

    expect(client.screens, [AnalyticsScreen.settings.id]);
  });

  testWidgets('counts nothing for a route that is not an app page', (
    tester,
  ) async {
    final context = await pumpNavigator(tester);

    Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const SizedBox.shrink()));
    await tester.pumpAndSettle();

    expect(client.screens, isEmpty);
  });
}

final class _Page extends StatelessWidget implements AppPage {
  const _Page(this.screen);

  @override
  final AnalyticsScreen screen;

  @override
  Widget build(BuildContext context) => Text(screen.id);
}
