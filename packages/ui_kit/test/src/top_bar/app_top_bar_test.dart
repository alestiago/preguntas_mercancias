import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its title and icons', (tester) async {
    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        home: Scaffold(
          appBar: AppTopBar(
            leading: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.arrow_back),
            ),
            title: const Text('Ajustes'),
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
            ],
          ),
        ),
      ),
    );

    final style = tester.renderedStyleOf('Ajustes');
    expect(style.fontWeight, FontWeight.w600);
    expect(style.color, testTheme.colors.onSurface);
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.search))).color,
      testTheme.colors.onSurfaceMuted,
    );
  });

  testWidgets('its preferred size includes the bottom', (tester) async {
    const bar = AppTopBar(
      title: Text('Pendientes'),
      bottom: SizedBox(height: 3),
      bottomHeight: 3,
    );

    expect(bar.preferredSize.height, 59);
  });

  testWidgets('shows its bottom under the bar', (tester) async {
    await tester.pumpUiKit(
      const AppTopBar(
        title: Text('Pendientes'),
        bottom: SizedBox(key: Key('bottom'), height: 3),
        bottomHeight: 3,
      ),
    );

    expect(
      tester.getTopLeft(find.byKey(const Key('bottom'))).dy,
      greaterThan(tester.getBottomLeft(find.text('Pendientes')).dy),
    );
  });

  testWidgets('its title is a header', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(const AppTopBar(title: Text('Historial')));

    expect(
      tester.getSemantics(find.text('Historial')),
      matchesSemantics(isHeader: true, label: 'Historial'),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppTopBar(
        title: Text('Ajustes'),
        style: AppTopBarStyle(titleTextStyle: TextStyle(color: Colors.purple)),
      ),
    );

    final style = tester.renderedStyleOf('Ajustes');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, FontWeight.w600);
  });

  testWidgets('shows a back button when the route can go back', (tester) async {
    await tester.pumpUiKit(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const Scaffold(appBar: AppTopBar(title: Text('Ajustes'))),
            ),
          ),
          child: const Text('Abrir'),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
  });

  testWidgets('shows no back button on the first route', (tester) async {
    await tester.pumpUiKit(const AppTopBar(title: Text('Inicio')));

    expect(find.byType(BackButton), findsNothing);
  });
}
