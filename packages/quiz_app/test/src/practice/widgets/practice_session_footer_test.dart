import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/bloc/practice_bloc.dart';
import 'package:quiz_app/src/practice/widgets/practice_session_footer.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('keeps each label on one line on a phone', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpLocalizedPage(
      Scaffold(
        bottomNavigationBar: PracticeSessionFooter(
          primaryAction: PracticePrimaryAction.next,
          isPrimaryActionEnabled: true,
          isPreviousActionEnabled: true,
          onPrimaryAction: () {},
          onPreviousQuestion: () {},
        ),
      ),
    );

    // A label that wraps is twice as tall as one that doesn't.
    final lineHeight = tester.getSize(find.text('Anterior')).height;
    expect(tester.getSize(find.text('Siguiente')).height, lineHeight);
  });
}
