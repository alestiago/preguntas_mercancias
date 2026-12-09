import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('its theme reaches other routes', (tester) async {
    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AppPill(child: Text('next')),
              ),
            ),
            child: const Text('Go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    expect(
      tester.renderedStyleOf('next').color,
      testTheme.colors.onAccentContainer,
    );
  });

  testWidgets('builds the title under its localizations', (tester) async {
    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        title: 'Ignored',
        onGenerateTitle: (context) =>
            'Title in ${Localizations.localeOf(context).languageCode}',
        home: const SizedBox(),
      ),
    );

    expect(tester.widget<Title>(find.byType(Title)).title, 'Title in en');
  });

  testWidgets('lists the font license', (tester) async {
    await tester.pumpUiKit(const SizedBox());

    final licenses = await tester.runAsync(
      () => LicenseRegistry.licenses.toList(),
    );
    final inter = licenses!.where((entry) => entry.packages.contains('Inter'));
    expect(inter, hasLength(1));
    expect(
      inter.single.paragraphs.map((paragraph) => paragraph.text).join(' '),
      contains('SIL Open Font License'),
    );
  });
}
