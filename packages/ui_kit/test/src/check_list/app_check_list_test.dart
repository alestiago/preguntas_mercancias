import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its titles, subtitles and checks', (tester) async {
    await tester.pumpUiKit(
      const AppCheckList(
        items: [
          AppCheckListItem(
            title: Text('Unlimited exams'),
            subtitle: Text('2 of 3 left'),
          ),
          AppCheckListItem(title: Text('Your own presets')),
        ],
      ),
    );

    final colors = testTheme.colors;
    final title = tester.renderedStyleOf('Unlimited exams');
    expect(title.color, colors.onSurface);
    expect(title.fontWeight, FontWeight.w500);
    expect(tester.renderedStyleOf('2 of 3 left').color, colors.onSurfaceMuted);

    final checks = find.byIcon(Icons.check);
    expect(checks, findsNWidgets(2));
    final iconTheme = IconTheme.of(tester.element(checks.first));
    expect(iconTheme.color, colors.accent);
    expect(iconTheme.size, 20);
  });

  testWidgets('an item may replace the check with its own icon', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppCheckList(
        items: [
          AppCheckListItem(
            title: Text('Ads'),
            icon: Icon(Icons.remove, semanticLabel: 'Not included'),
          ),
        ],
      ),
    );

    expect(find.byIcon(Icons.check), findsNothing);
    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.remove)));
    expect(iconTheme.color, testTheme.colors.accent);
  });

  testWidgets('reads each item as one, without the check', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const AppCheckList(
        items: [
          AppCheckListItem(
            title: Text('Unlimited exams'),
            subtitle: Text('2 of 3 left'),
          ),
        ],
      ),
    );

    expect(
      tester.getSemantics(find.text('Unlimited exams')),
      matchesSemantics(label: 'Unlimited exams\n2 of 3 left'),
    );
    semantics.dispose();
  });

  testWidgets('centers the check on the first line of the title', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const SizedBox(
        width: 160,
        child: AppCheckList(
          items: [
            AppCheckListItem(
              title: Text('A title long enough to wrap onto more lines'),
            ),
          ],
        ),
      ),
    );

    final check = tester.getRect(find.byIcon(Icons.check));
    final title = tester.getRect(find.textContaining('A title'));
    final style = tester.renderedStyleOf(
      'A title long enough to wrap onto more lines',
    );
    final firstLineCenter =
        title.top + style.fontSize! * (style.height ?? 1) / 2;
    expect(check.center.dy, moreOrLessEquals(firstLineCenter, epsilon: 1));
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppCheckList(
        style: AppCheckListStyle(
          iconColor: Colors.purple,
          titleTextStyle: TextStyle(color: Colors.indigo),
        ),
        items: [AppCheckListItem(title: Text('Unlimited exams'))],
      ),
    );

    final title = tester.renderedStyleOf('Unlimited exams');
    expect(title.color, Colors.indigo);
    expect(title.fontWeight, FontWeight.w500);
    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.check)));
    expect(iconTheme.color, Colors.purple);
  });
}
